import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_session_entity.freezed.dart';

/// Represents an active authenticated session.
@freezed
class AuthSessionEntity with _$AuthSessionEntity {
  const factory AuthSessionEntity({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required DateTime expiresAt,
  }) = _AuthSessionEntity;

  const AuthSessionEntity._();

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
