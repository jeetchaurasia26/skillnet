import 'package:equatable/equatable.dart';

/// Base class for all domain-level failures.
/// Every repository method returns Either<Failure, T>.
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

// ── Authentication Failures ───────────────────────────────────────────────────
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

class InvalidPhoneFailure extends AuthFailure {
  const InvalidPhoneFailure() : super('Invalid phone number.', code: 'invalid_phone');
}

class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure() : super('Invalid or expired OTP.', code: 'invalid_otp');
}

class OtpExpiredFailure extends AuthFailure {
  const OtpExpiredFailure() : super('OTP has expired. Please request a new one.', code: 'otp_expired');
}

class UserBannedFailure extends AuthFailure {
  const UserBannedFailure() : super('This account has been suspended.', code: 'user_banned');
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure() : super('Session expired. Please sign in again.', code: 'session_expired');
}

// ── Network Failures ──────────────────────────────────────────────────────────
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'No internet connection.']) : super(message, code: 'network_error');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('Request timed out. Please retry.', code: 'timeout');
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error. We are on it!']) : super(message, code: 'server_error');
}

// ── Validation Failures ───────────────────────────────────────────────────────
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

// ── Not Found Failures ────────────────────────────────────────────────────────
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Resource not found.']) : super(message, code: 'not_found');
}

// ── Permission Failures ───────────────────────────────────────────────────────
class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Permission denied.']) : super(message, code: 'permission_denied');
}

// ── Storage Failures ──────────────────────────────────────────────────────────
class StorageFailure extends Failure {
  const StorageFailure([String message = 'File upload failed.']) : super(message, code: 'storage_error');
}

// ── Unknown Failure ───────────────────────────────────────────────────────────
class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'Something went wrong.']) : super(message, code: 'unknown');
}
