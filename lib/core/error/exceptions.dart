/// App-level exceptions thrown in data layer.
/// These are caught in repositories and converted to Failures.

class AppException implements Exception {
  final String message;
  final String? code;
  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException($code): $message';
}

// ── Auth Exceptions ───────────────────────────────────────────────────────────
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

class InvalidPhoneException extends AuthException {
  const InvalidPhoneException() : super('Invalid phone number.', code: 'invalid_phone');
}

class InvalidOtpException extends AuthException {
  const InvalidOtpException() : super('Invalid or expired OTP.', code: 'invalid_otp');
}

class OtpExpiredException extends AuthException {
  const OtpExpiredException() : super('OTP has expired.', code: 'otp_expired');
}

class TooManyRequestsException extends AuthException {
  const TooManyRequestsException()
      : super('Too many attempts. Please wait before retrying.', code: 'too_many_requests');
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException() : super('User not found.', code: 'user_not_found');
}

class EmailAlreadyInUseException extends AuthException {
  const EmailAlreadyInUseException()
      : super('An account with this email already exists.', code: 'email_in_use');
}

class WrongPasswordException extends AuthException {
  const WrongPasswordException()
      : super('Incorrect password.', code: 'wrong_password');
}

class UserBannedException extends AuthException {
  const UserBannedException()
      : super('This account has been suspended.', code: 'user_banned');
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException()
      : super('Session expired. Please sign in again.', code: 'session_expired');
}

// ── Network Exceptions ────────────────────────────────────────────────────────
class NetworkException extends AppException {
  const NetworkException([String message = 'No internet connection.'])
      : super(message, code: 'network_error');
}

class TimeoutException extends AppException {
  const TimeoutException()
      : super('Request timed out. Please retry.', code: 'timeout');
}

class ServerException extends AppException {
  const ServerException([String message = 'Server error.'])
      : super(message, code: 'server_error');
}

// ── Storage Exceptions ────────────────────────────────────────────────────────
class StorageException extends AppException {
  const StorageException([String message = 'File operation failed.'])
      : super(message, code: 'storage_error');
}

class FileTooLargeException extends StorageException {
  const FileTooLargeException()
      : super('File is too large. Maximum size is 50MB.');
}

class InvalidFileTypeException extends StorageException {
  const InvalidFileTypeException()
      : super('Invalid file type.');
}

// ── Permission Exceptions ─────────────────────────────────────────────────────
class PermissionException extends AppException {
  const PermissionException([String message = 'Permission denied.'])
      : super(message, code: 'permission_denied');
}

class LocationPermissionException extends PermissionException {
  const LocationPermissionException()
      : super('Location permission is required for nearby search.');
}

class CameraPermissionException extends PermissionException {
  const CameraPermissionException()
      : super('Camera permission is required to upload photos.');
}

// ── Validation Exceptions ─────────────────────────────────────────────────────
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

// ── Not Found Exceptions ──────────────────────────────────────────────────────
class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found.'])
      : super(message, code: 'not_found');
}

// ── Moderation Exceptions ─────────────────────────────────────────────────────
class ContactSharingException extends AppException {
  const ContactSharingException()
      : super(
          'Contact sharing is not allowed. Please use in-app messaging.',
          code: 'contact_sharing',
        );
}
