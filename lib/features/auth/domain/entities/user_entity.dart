import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

/// Account types supported by the platform.
enum AccountType {
  business,
  customer,
  digitalSkill,
  serviceProvider;

  String get label {
    switch (this) {
      case AccountType.business:        return 'Business / Startup';
      case AccountType.customer:        return 'Customer';
      case AccountType.digitalSkill:    return 'Digital Skill Provider';
      case AccountType.serviceProvider: return 'Service Provider';
    }
  }

  String get sublabel {
    switch (this) {
      case AccountType.business:        return 'Post digital requirements & hire talent';
      case AccountType.customer:        return 'Find nearby service providers';
      case AccountType.digitalSkill:    return 'Developer, designer, marketer, editor';
      case AccountType.serviceProvider: return 'Electrician, painter, artist, tutor';
    }
  }

  String get dbValue {
    switch (this) {
      case AccountType.business:        return 'business';
      case AccountType.customer:        return 'customer';
      case AccountType.digitalSkill:    return 'digital_skill';
      case AccountType.serviceProvider: return 'service_provider';
    }
  }

  static AccountType fromDb(String value) {
    switch (value) {
      case 'business':         return AccountType.business;
      case 'digital_skill':    return AccountType.digitalSkill;
      case 'service_provider': return AccountType.serviceProvider;
      default:                 return AccountType.customer;
    }
  }
}

/// Verification trust levels.
enum VerificationLevel {
  none,
  basic,
  identity,
  premium;

  String get label {
    switch (this) {
      case VerificationLevel.none:     return 'Unverified';
      case VerificationLevel.basic:    return 'Basic Verified';
      case VerificationLevel.identity: return 'Identity Verified';
      case VerificationLevel.premium:  return 'Premium Verified';
    }
  }

  static VerificationLevel fromDb(String value) {
    switch (value) {
      case 'basic':    return VerificationLevel.basic;
      case 'identity': return VerificationLevel.identity;
      case 'premium':  return VerificationLevel.premium;
      default:         return VerificationLevel.none;
    }
  }
}

/// Immutable domain entity representing an authenticated user.
@freezed
class UserEntity with _$UserEntity {
  const UserEntity._();

  const factory UserEntity({
    required String id,
    required String firebaseUid,
    String? phone,
    String? email,
    required String fullName,
    String? avatarUrl,
    required List<AccountType> accountTypes,
    required AccountType primaryAccountType,
    required VerificationLevel verificationLevel,
    required bool isActive,
    required bool isBanned,
    DateTime? lastSeenAt,
    required DateTime createdAt,
  }) = _UserEntity;

  /// Whether the user has completed onboarding (has a non-default account type setup).
  bool get hasCompletedOnboarding => accountTypes.isNotEmpty;

  /// Whether the user is at least basic verified.
  bool get isVerified => verificationLevel != VerificationLevel.none;

  /// Display initials for avatar fallback.
  String get initials {
    final parts = fullName.trim().split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
