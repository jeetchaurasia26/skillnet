// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String,
  firebaseUid: json['firebase_uid'] as String,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  fullName: json['full_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  accountTypes: (json['account_types'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  primaryAccountType: json['primary_account_type'] as String,
  verificationLevel: json['verification_level'] as String,
  isActive: json['is_active'] as bool,
  isBanned: json['is_banned'] as bool,
  lastSeenAt: json['last_seen_at'] == null
      ? null
      : DateTime.parse(json['last_seen_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'firebase_uid': instance.firebaseUid,
  'phone': instance.phone,
  'email': instance.email,
  'full_name': instance.fullName,
  'avatar_url': instance.avatarUrl,
  'account_types': instance.accountTypes,
  'primary_account_type': instance.primaryAccountType,
  'verification_level': instance.verificationLevel,
  'is_active': instance.isActive,
  'is_banned': instance.isBanned,
  'last_seen_at': instance.lastSeenAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};
