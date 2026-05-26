import 'dart:async';

// Firebase imports — aliased to avoid conflict with supabase types
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

// Supabase — aliased to avoid conflict with firebase types
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:flutter/foundation.dart';
import 'package:skillnet/core/error/exceptions.dart' as app_ex;
import 'package:skillnet/core/config/supabase_config.dart';
import '../models/user_model.dart';

/// Remote data source — handles Firebase Auth + Supabase sync.
class AuthRemoteDataSource {
  final fb.FirebaseAuth _firebaseAuth;
  final sb.SupabaseClient _supabase;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSource({
    required fb.FirebaseAuth firebaseAuth,
    required sb.SupabaseClient supabase,
    required GoogleSignIn googleSignIn,
  })  : _firebaseAuth = firebaseAuth,
        _supabase = supabase,
        _googleSignIn = googleSignIn;

  // ── Public accessors ───────────────────────────────────────────────────────
  fb.User? get currentFirebaseUser => _firebaseAuth.currentUser;

  // ── Phone OTP ──────────────────────────────────────────────────────────────
  Future<String> sendPhoneOtp(String phoneNumber) async {
    final completer = _VerificationCompleter();
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          completer.complete(credential.smsCode ?? '');
        },
        verificationFailed: (e) {
          if (e.code == 'invalid-phone-number') {
            completer.completeError(const app_ex.InvalidPhoneException());
          } else if (e.code == 'too-many-requests') {
            completer.completeError(const app_ex.TooManyRequestsException());
          } else {
            completer.completeError(app_ex.AuthException(e.message ?? 'OTP send failed'));
          }
        },
        codeSent: (verificationId, _) {
          completer.complete(verificationId);
        },
        codeAutoRetrievalTimeout: (_) {},
      );
      return await completer.future;
    } on app_ex.AppException {
      rethrow;
    } catch (e) {
      throw app_ex.AuthException('Failed to send OTP: $e');
    }
  }

  Future<UserModel> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
    required String verificationId,
  }) async {
    try {
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      final result = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = result.user;
      if (firebaseUser == null) throw const app_ex.AuthException('Sign in failed');
      return await _syncUserToSupabase(firebaseUser: firebaseUser, phone: phoneNumber);
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') throw const app_ex.InvalidOtpException();
      if (e.code == 'session-expired') throw const app_ex.OtpExpiredException();
      throw app_ex.AuthException(e.message ?? 'OTP verification failed');
    }
  }

  // ── Email / Password ───────────────────────────────────────────────────────
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) throw const app_ex.AuthException('Sign in failed');
      return await _fetchOrCreateSupabaseUser(
        supabaseUserId: response.user!.id,
        email: email,
        fullName: response.user!.userMetadata?['full_name'] ?? '',
      );
    } on app_ex.AppException {
      rethrow;
    } on sb.AuthApiException catch (e) {
      if (e.statusCode == '400') throw const app_ex.WrongPasswordException();
      throw app_ex.AuthException(e.message);
    } catch (e) {
      throw app_ex.AuthException('Sign in failed: $e');
    }
  }

  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.user == null) throw const app_ex.AuthException('Sign up failed');
      return await _fetchOrCreateSupabaseUser(
        supabaseUserId: response.user!.id,
        email: email,
        fullName: fullName,
      );
    } on sb.AuthApiException catch (e) {
      if (e.message.toLowerCase().contains('already registered')) {
        throw const app_ex.EmailAlreadyInUseException();
      }
      throw app_ex.AuthException(e.message);
    } catch (e) {
      throw app_ex.AuthException('Sign up failed: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw app_ex.AuthException('Password reset failed: $e');
    }
  }

  // ── Google Sign-In ─────────────────────────────────────────────────────────
  Future<UserModel> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        await _supabase.auth.signInWithOAuth(sb.OAuthProvider.google);
        final user = _supabase.auth.currentUser;
        if (user == null) throw const app_ex.AuthException('Google sign in failed');
        return await _fetchOrCreateSupabaseUser(
          supabaseUserId: user.id,
          email: user.email ?? '',
          fullName: user.userMetadata?['full_name'] ?? '',
          avatarUrl: user.userMetadata?['avatar_url'],
        );
      }

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const app_ex.AuthException('Google sign in cancelled');

      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = result.user;
      if (firebaseUser == null) throw const app_ex.AuthException('Google sign in failed');

      return await _syncUserToSupabase(
        firebaseUser: firebaseUser,
        email: firebaseUser.email,
        avatarUrl: firebaseUser.photoURL,
      );
    } on app_ex.AppException {
      rethrow;
    } catch (e) {
      throw app_ex.AuthException('Google sign in failed: $e');
    }
  }

  // ── Apple Sign-In ──────────────────────────────────────────────────────────
  Future<UserModel> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = fb.OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final result = await _firebaseAuth.signInWithCredential(oauthCredential);
      final firebaseUser = result.user;
      if (firebaseUser == null) throw const app_ex.AuthException('Apple sign in failed');

      final fullName = [appleCredential.givenName, appleCredential.familyName]
          .where((n) => n != null && n.isNotEmpty)
          .join(' ');

      return await _syncUserToSupabase(
        firebaseUser: firebaseUser,
        email: appleCredential.email ?? firebaseUser.email,
        fullNameOverride: fullName.isNotEmpty ? fullName : null,
      );
    } on app_ex.AppException {
      rethrow;
    } catch (e) {
      throw app_ex.AuthException('Apple sign in failed: $e');
    }
  }

  // ── Sign Out ───────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _supabase.auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw app_ex.AuthException('Sign out failed: $e');
    }
  }

  // ── Get current user ───────────────────────────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      final response = await SupabaseConfig.usersTable
          .select()
          .eq('firebase_uid', firebaseUser.uid)
          .maybeSingle();

      if (response == null) return null;
      return UserModel.fromJson(response);
    } catch (e) {
      throw app_ex.AuthException('Failed to get current user: $e');
    }
  }

  // ── Auth state stream ──────────────────────────────────────────────────────
  Stream<UserModel?> get authStateChanges async* {
    await for (final firebaseUser in _firebaseAuth.authStateChanges()) {
      if (firebaseUser == null) {
        yield null;
      } else {
        try {
          yield await getCurrentUser();
        } catch (_) {
          yield null;
        }
      }
    }
  }

  // ── Profile management ─────────────────────────────────────────────────────
  Future<UserModel> createUserProfile({
    required String firebaseUid,
    required String fullName,
    required String primaryAccountType,
    List<String> accountTypes = const ['customer'],
    String? phone,
    String? email,
    String? avatarUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        'firebase_uid': firebaseUid,
        'full_name': fullName,
        'primary_account_type': primaryAccountType,
        'account_types': accountTypes,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };
      final response = await SupabaseConfig.usersTable
          .upsert(data, onConflict: 'firebase_uid')
          .select()
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      throw app_ex.AuthException('Profile creation failed: $e');
    }
  }

  Future<UserModel> updateAccountTypes(String userId, List<String> types) async {
    try {
      final response = await SupabaseConfig.usersTable
          .update({'account_types': types})
          .eq('id', userId)
          .select()
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      throw app_ex.AuthException('Failed to update account types: $e');
    }
  }

  Future<void> updateLastSeen(String userId) async {
    try {
      await SupabaseConfig.usersTable
          .update({'last_seen_at': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (_) {}
  }

  // ── Private helpers ────────────────────────────────────────────────────────
  Future<UserModel> _syncUserToSupabase({
    required fb.User firebaseUser,
    String? phone,
    String? email,
    String? avatarUrl,
    String? fullNameOverride,
  }) async {
    final fullName = fullNameOverride ??
        firebaseUser.displayName ??
        firebaseUser.email?.split('@').first ??
        'SkillNet User';

    final data = <String, dynamic>{
      'firebase_uid': firebaseUser.uid,
      'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null || firebaseUser.email != null) 'email': email ?? firebaseUser.email,
      if (avatarUrl != null || firebaseUser.photoURL != null)
        'avatar_url': avatarUrl ?? firebaseUser.photoURL,
    };

    final response = await SupabaseConfig.usersTable
        .upsert(data, onConflict: 'firebase_uid')
        .select()
        .single();
    return UserModel.fromJson(response);
  }

  Future<UserModel> _fetchOrCreateSupabaseUser({
    required String supabaseUserId,
    required String email,
    required String fullName,
    String? avatarUrl,
  }) async {
    final existing = await SupabaseConfig.usersTable
        .select()
        .eq('email', email)
        .maybeSingle();
    if (existing != null) return UserModel.fromJson(existing);

    final created = await SupabaseConfig.usersTable
        .insert({
          'firebase_uid': supabaseUserId,
          'full_name': fullName,
          'email': email,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        })
        .select()
        .single();
    return UserModel.fromJson(created);
  }
}

// ── Async completer for Firebase phone verification ────────────────────────────
class _VerificationCompleter {
  bool _completed = false;
  final _result = Completer<String>();

  Future<String> get future => _result.future;

  void complete(String value) {
    if (!_completed) {
      _completed = true;
      _result.complete(value);
    }
  }

  void completeError(Object error) {
    if (!_completed) {
      _completed = true;
      _result.completeError(error);
    }
  }
}
