import 'package:dartz/dartz.dart';
import 'package:skillnet/core/error/failures.dart';
import '../entities/user_entity.dart';
import '../entities/auth_session_entity.dart';

/// Abstract contract for all authentication operations.
/// Implemented in the data layer by [AuthRepositoryImpl].
abstract interface class AuthRepository {
  // ── Phone OTP ─────────────────────────────────────────────────────────────
  /// Send a 6-digit OTP to [phoneNumber] via Firebase.
  Future<Either<Failure, Unit>> sendPhoneOtp(String phoneNumber);

  /// Verify OTP and return a session on success.
  Future<Either<Failure, AuthSessionEntity>> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
    required String verificationId,
  });

  // ── Email / Password ──────────────────────────────────────────────────────
  Future<Either<Failure, AuthSessionEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthSessionEntity>> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  });

  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email);

  // ── Social ────────────────────────────────────────────────────────────────
  Future<Either<Failure, AuthSessionEntity>> signInWithGoogle();
  Future<Either<Failure, AuthSessionEntity>> signInWithApple();

  // ── Session management ────────────────────────────────────────────────────
  Future<Either<Failure, Unit>> signOut();
  Future<Either<Failure, UserEntity?>> getCurrentUser();
  Future<Either<Failure, bool>> isAuthenticated();

  /// Stream of auth state changes (null = signed out).
  Stream<UserEntity?> get authStateChanges;

  // ── User profile setup ────────────────────────────────────────────────────
  /// Called after account type selection to create the user record in Supabase.
  Future<Either<Failure, UserEntity>> createUserProfile({
    required String fullName,
    required AccountType primaryAccountType,
    List<AccountType> additionalTypes,
    String? phone,
    String? email,
  });

  /// Update which account types the user has enabled.
  Future<Either<Failure, UserEntity>> updateAccountTypes(
    List<AccountType> types,
  );

  /// Update last_seen_at for activity tracking.
  Future<Either<Failure, Unit>> updateLastSeen();
}
