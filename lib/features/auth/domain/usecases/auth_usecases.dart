import 'package:dartz/dartz.dart';
import 'package:skillnet/core/error/failures.dart';
import '../entities/user_entity.dart';
import '../entities/auth_session_entity.dart';
import '../repositories/auth_repository.dart';

// ── SendPhoneOtpUseCase ───────────────────────────────────────────────────────
class SendPhoneOtpUseCase {
  final AuthRepository _repo;
  const SendPhoneOtpUseCase(this._repo);

  Future<Either<Failure, Unit>> call(String phoneNumber) =>
      _repo.sendPhoneOtp(phoneNumber);
}

// ── VerifyPhoneOtpUseCase ─────────────────────────────────────────────────────
class VerifyPhoneOtpUseCase {
  final AuthRepository _repo;
  const VerifyPhoneOtpUseCase(this._repo);

  Future<Either<Failure, AuthSessionEntity>> call({
    required String phoneNumber,
    required String otp,
    required String verificationId,
  }) =>
      _repo.verifyPhoneOtp(
        phoneNumber: phoneNumber,
        otp: otp,
        verificationId: verificationId,
      );
}

// ── SignInWithEmailUseCase ────────────────────────────────────────────────────
class SignInWithEmailUseCase {
  final AuthRepository _repo;
  const SignInWithEmailUseCase(this._repo);

  Future<Either<Failure, AuthSessionEntity>> call({
    required String email,
    required String password,
  }) =>
      _repo.signInWithEmail(email: email, password: password);
}

// ── SignUpWithEmailUseCase ────────────────────────────────────────────────────
class SignUpWithEmailUseCase {
  final AuthRepository _repo;
  const SignUpWithEmailUseCase(this._repo);

  Future<Either<Failure, AuthSessionEntity>> call({
    required String email,
    required String password,
    required String fullName,
  }) =>
      _repo.signUpWithEmail(email: email, password: password, fullName: fullName);
}

// ── SignInWithGoogleUseCase ───────────────────────────────────────────────────
class SignInWithGoogleUseCase {
  final AuthRepository _repo;
  const SignInWithGoogleUseCase(this._repo);

  Future<Either<Failure, AuthSessionEntity>> call() => _repo.signInWithGoogle();
}

// ── SignInWithAppleUseCase ────────────────────────────────────────────────────
class SignInWithAppleUseCase {
  final AuthRepository _repo;
  const SignInWithAppleUseCase(this._repo);

  Future<Either<Failure, AuthSessionEntity>> call() => _repo.signInWithApple();
}

// ── SignOutUseCase ────────────────────────────────────────────────────────────
class SignOutUseCase {
  final AuthRepository _repo;
  const SignOutUseCase(this._repo);

  Future<Either<Failure, Unit>> call() => _repo.signOut();
}

// ── GetCurrentUserUseCase ─────────────────────────────────────────────────────
class GetCurrentUserUseCase {
  final AuthRepository _repo;
  const GetCurrentUserUseCase(this._repo);

  Future<Either<Failure, UserEntity?>> call() => _repo.getCurrentUser();
}

// ── CreateUserProfileUseCase ──────────────────────────────────────────────────
class CreateUserProfileUseCase {
  final AuthRepository _repo;
  const CreateUserProfileUseCase(this._repo);

  Future<Either<Failure, UserEntity>> call({
    required String fullName,
    required AccountType primaryAccountType,
    List<AccountType> additionalTypes = const [],
    String? phone,
    String? email,
  }) =>
      _repo.createUserProfile(
        fullName: fullName,
        primaryAccountType: primaryAccountType,
        additionalTypes: additionalTypes,
        phone: phone,
        email: email,
      );
}
