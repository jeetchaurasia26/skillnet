import 'package:dartz/dartz.dart';
import 'package:skillnet/core/error/exceptions.dart';
import 'package:skillnet/core/error/failures.dart';
import '../../domain/entities/auth_session_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Concrete implementation of [AuthRepository].
/// Maps exceptions from the data layer to [Failure] types.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  const AuthRepositoryImpl(this._dataSource);

  // ── Phone OTP ─────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, Unit>> sendPhoneOtp(String phoneNumber) async {
    try {
      await _dataSource.sendPhoneOtp(phoneNumber);
      return const Right(unit);
    } on InvalidPhoneException {
      return const Left(InvalidPhoneFailure());
    } on TooManyRequestsException {
      return Left(AuthFailure('Too many attempts. Please wait.', code: 'too_many_requests'));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
    required String verificationId,
  }) async {
    try {
      await _dataSource.verifyPhoneOtp(
        phoneNumber: phoneNumber,
        otp: otp,
        verificationId: verificationId,
      );
      final session = _buildSession();
      return Right(session);
    } on InvalidOtpException {
      return const Left(InvalidOtpFailure());
    } on OtpExpiredException {
      return const Left(OtpExpiredFailure());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  // ── Email ─────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, AuthSessionEntity>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _dataSource.signInWithEmail(email: email, password: password);
      return Right(_buildSession());
    } on WrongPasswordException {
      return Left(AuthFailure('Incorrect email or password.', code: 'wrong_password'));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      await _dataSource.signUpWithEmail(
          email: email, password: password, fullName: fullName);
      return Right(_buildSession());
    } on EmailAlreadyInUseException {
      return Left(AuthFailure('An account with this email already exists.',
          code: 'email_in_use'));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await _dataSource.sendPasswordResetEmail(email);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  // ── Social ────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, AuthSessionEntity>> signInWithGoogle() async {
    try {
      await _dataSource.signInWithGoogle();
      return Right(_buildSession());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> signInWithApple() async {
    try {
      await _dataSource.signInWithApple();
      return Right(_buildSession());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  // ── Session ───────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _dataSource.signOut();
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final model = await _dataSource.getCurrentUser();
      return Right(model?.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final model = await _dataSource.getCurrentUser();
      return Right(model != null);
    } catch (_) {
      return const Right(false);
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges =>
      _dataSource.authStateChanges.map((m) => m?.toEntity());

  // ── Profile setup ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity>> createUserProfile({
    required String fullName,
    required AccountType primaryAccountType,
    List<AccountType> additionalTypes = const [],
    String? phone,
    String? email,
  }) async {
    try {
      final allTypes = {primaryAccountType, ...additionalTypes}
          .map((t) => t.dbValue)
          .toList();

      final fbUser = _dataSource.currentFirebaseUser;
      if (fbUser == null) return const Left(SessionExpiredFailure());

      final model = await _dataSource.createUserProfile(
        firebaseUid: fbUser.uid,
        fullName: fullName,
        primaryAccountType: primaryAccountType.dbValue,
        accountTypes: allTypes,
        phone: phone,
        email: email,
        avatarUrl: fbUser.photoURL,
      );
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateAccountTypes(
      List<AccountType> types) async {
    try {
      final current = await _dataSource.getCurrentUser();
      if (current == null) return const Left(SessionExpiredFailure());
      final model = await _dataSource.updateAccountTypes(
        current.id,
        types.map((t) => t.dbValue).toList(),
      );
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateLastSeen() async {
    try {
      final user = await _dataSource.getCurrentUser();
      if (user != null) await _dataSource.updateLastSeen(user.id);
      return const Right(unit);
    } catch (_) {
      return const Right(unit); // non-critical
    }
  }

  // ── Helper ────────────────────────────────────────────────────────────────
  AuthSessionEntity _buildSession() {
    final session = sb.Supabase.instance.client.auth.currentSession;
    return AuthSessionEntity(
      accessToken: session?.accessToken ?? '',
      refreshToken: session?.refreshToken ?? '',
      userId: session?.user.id ?? '',
      expiresAt: session != null
          ? DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000)
          : DateTime.now().add(const Duration(hours: 1)),
    );
  }
}
