import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

/// Data-layer model for [UserEntity]. Plain json_serializable (no Freezed).
/// Supabase snake_case field names are mapped via @JsonKey.
@JsonSerializable(explicitToJson: true)
class UserModel {
  final String id;

  @JsonKey(name: 'firebase_uid')
  final String firebaseUid;

  final String? phone;
  final String? email;

  @JsonKey(name: 'full_name')
  final String fullName;

  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  @JsonKey(name: 'account_types')
  final List<String> accountTypes;

  @JsonKey(name: 'primary_account_type')
  final String primaryAccountType;

  @JsonKey(name: 'verification_level')
  final String verificationLevel;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'is_banned')
  final bool isBanned;

  @JsonKey(name: 'last_seen_at')
  final DateTime? lastSeenAt;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.firebaseUid,
    this.phone,
    this.email,
    required this.fullName,
    this.avatarUrl,
    required this.accountTypes,
    required this.primaryAccountType,
    required this.verificationLevel,
    required this.isActive,
    required this.isBanned,
    this.lastSeenAt,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Convert to domain entity.
  UserEntity toEntity() => UserEntity(
        id: id,
        firebaseUid: firebaseUid,
        phone: phone,
        email: email,
        fullName: fullName,
        avatarUrl: avatarUrl,
        accountTypes: accountTypes.map(AccountType.fromDb).toList(),
        primaryAccountType: AccountType.fromDb(primaryAccountType),
        verificationLevel: VerificationLevel.fromDb(verificationLevel),
        isActive: isActive,
        isBanned: isBanned,
        lastSeenAt: lastSeenAt,
        createdAt: createdAt,
      );
}
