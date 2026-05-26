import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skillnet/core/error/failures.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_provider.g.dart';

// ── Infrastructure providers ──────────────────────────────────────────────────
@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  return AuthRemoteDataSource(
    firebaseAuth: FirebaseAuth.instance,
    supabase: Supabase.instance.client,
    googleSignIn: GoogleSignIn(),
  );
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
}

// ── Use case providers ────────────────────────────────────────────────────────
@riverpod
SendPhoneOtpUseCase sendPhoneOtpUseCase(Ref ref) =>
    SendPhoneOtpUseCase(ref.watch(authRepositoryProvider));

@riverpod
VerifyPhoneOtpUseCase verifyPhoneOtpUseCase(Ref ref) =>
    VerifyPhoneOtpUseCase(ref.watch(authRepositoryProvider));

@riverpod
SignInWithGoogleUseCase signInWithGoogleUseCase(Ref ref) =>
    SignInWithGoogleUseCase(ref.watch(authRepositoryProvider));

@riverpod
SignInWithAppleUseCase signInWithAppleUseCase(Ref ref) =>
    SignInWithAppleUseCase(ref.watch(authRepositoryProvider));

@riverpod
SignInWithEmailUseCase signInWithEmailUseCase(Ref ref) =>
    SignInWithEmailUseCase(ref.watch(authRepositoryProvider));

@riverpod
SignOutUseCase signOutUseCase(Ref ref) =>
    SignOutUseCase(ref.watch(authRepositoryProvider));

@riverpod
CreateUserProfileUseCase createUserProfileUseCase(Ref ref) =>
    CreateUserProfileUseCase(ref.watch(authRepositoryProvider));

// ── Auth state stream ─────────────────────────────────────────────────────────
@riverpod
Stream<UserEntity?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

// ── Current user ──────────────────────────────────────────────────────────────
@riverpod
Future<UserEntity?> currentUser(Ref ref) async {
  final result = await ref.watch(authRepositoryProvider).getCurrentUser();
  return result.fold((_) => null, (user) => user);
}

// ── Auth Notifier — manages sign-in actions and state ─────────────────────────
class AuthState {
  final bool isLoading;
  final Failure? failure;
  final String? verificationId;
  final UserEntity? user;

  const AuthState({
    this.isLoading = false,
    this.failure,
    this.verificationId,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    Failure? failure,
    String? verificationId,
    UserEntity? user,
    bool clearFailure = false,
    bool clearUser = false,
  }) =>
      AuthState(
        isLoading: isLoading ?? this.isLoading,
        failure: clearFailure ? null : (failure ?? this.failure),
        verificationId: verificationId ?? this.verificationId,
        user: clearUser ? null : (user ?? this.user),
      );

  bool get hasError => failure != null;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() => const AuthState();

  // ── Phone OTP ───────────────────────────────────────────────────────────
  Future<bool> sendOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(sendPhoneOtpUseCaseProvider).call(phoneNumber);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String verificationId,
  }) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(verifyPhoneOtpUseCaseProvider).call(
          phoneNumber: phoneNumber,
          otp: otp,
          verificationId: verificationId,
        );
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  // ── Social ──────────────────────────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(signInWithGoogleUseCaseProvider).call();
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> signInWithApple() async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(signInWithAppleUseCaseProvider).call();
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  // ── Email ────────────────────────────────────────────────────────────────
  Future<bool> signInWithEmail({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(signInWithEmailUseCaseProvider).call(
          email: email,
          password: password,
        );
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  // ── Sign out ─────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    await ref.read(signOutUseCaseProvider).call();
    state = const AuthState();
  }

  // ── Profile setup ────────────────────────────────────────────────────────
  Future<bool> createProfile({
    required String fullName,
    required AccountType primaryAccountType,
    List<AccountType> additionalTypes = const [],
    String? phone,
    String? email,
  }) async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref.read(createUserProfileUseCaseProvider).call(
          fullName: fullName,
          primaryAccountType: primaryAccountType,
          additionalTypes: additionalTypes,
          phone: phone,
          email: email,
        );
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (user) {
        state = state.copyWith(isLoading: false, user: user);
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(clearFailure: true);
}
