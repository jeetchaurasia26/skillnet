// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$UserEntity {
  String get id => throw _privateConstructorUsedError;
  String get firebaseUid => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String get fullName => throw _privateConstructorUsedError;
  String? get avatarUrl => throw _privateConstructorUsedError;
  List<AccountType> get accountTypes => throw _privateConstructorUsedError;
  AccountType get primaryAccountType => throw _privateConstructorUsedError;
  VerificationLevel get verificationLevel => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  bool get isBanned => throw _privateConstructorUsedError;
  DateTime? get lastSeenAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of UserEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserEntityCopyWith<UserEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserEntityCopyWith<$Res> {
  factory $UserEntityCopyWith(
    UserEntity value,
    $Res Function(UserEntity) then,
  ) = _$UserEntityCopyWithImpl<$Res, UserEntity>;
  @useResult
  $Res call({
    String id,
    String firebaseUid,
    String? phone,
    String? email,
    String fullName,
    String? avatarUrl,
    List<AccountType> accountTypes,
    AccountType primaryAccountType,
    VerificationLevel verificationLevel,
    bool isActive,
    bool isBanned,
    DateTime? lastSeenAt,
    DateTime createdAt,
  });
}

/// @nodoc
class _$UserEntityCopyWithImpl<$Res, $Val extends UserEntity>
    implements $UserEntityCopyWith<$Res> {
  _$UserEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? firebaseUid = null,
    Object? phone = freezed,
    Object? email = freezed,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? accountTypes = null,
    Object? primaryAccountType = null,
    Object? verificationLevel = null,
    Object? isActive = null,
    Object? isBanned = null,
    Object? lastSeenAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            firebaseUid: null == firebaseUid
                ? _value.firebaseUid
                : firebaseUid // ignore: cast_nullable_to_non_nullable
                      as String,
            phone: freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String?,
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            fullName: null == fullName
                ? _value.fullName
                : fullName // ignore: cast_nullable_to_non_nullable
                      as String,
            avatarUrl: freezed == avatarUrl
                ? _value.avatarUrl
                : avatarUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            accountTypes: null == accountTypes
                ? _value.accountTypes
                : accountTypes // ignore: cast_nullable_to_non_nullable
                      as List<AccountType>,
            primaryAccountType: null == primaryAccountType
                ? _value.primaryAccountType
                : primaryAccountType // ignore: cast_nullable_to_non_nullable
                      as AccountType,
            verificationLevel: null == verificationLevel
                ? _value.verificationLevel
                : verificationLevel // ignore: cast_nullable_to_non_nullable
                      as VerificationLevel,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
            isBanned: null == isBanned
                ? _value.isBanned
                : isBanned // ignore: cast_nullable_to_non_nullable
                      as bool,
            lastSeenAt: freezed == lastSeenAt
                ? _value.lastSeenAt
                : lastSeenAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UserEntityImplCopyWith<$Res>
    implements $UserEntityCopyWith<$Res> {
  factory _$$UserEntityImplCopyWith(
    _$UserEntityImpl value,
    $Res Function(_$UserEntityImpl) then,
  ) = __$$UserEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String firebaseUid,
    String? phone,
    String? email,
    String fullName,
    String? avatarUrl,
    List<AccountType> accountTypes,
    AccountType primaryAccountType,
    VerificationLevel verificationLevel,
    bool isActive,
    bool isBanned,
    DateTime? lastSeenAt,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$UserEntityImplCopyWithImpl<$Res>
    extends _$UserEntityCopyWithImpl<$Res, _$UserEntityImpl>
    implements _$$UserEntityImplCopyWith<$Res> {
  __$$UserEntityImplCopyWithImpl(
    _$UserEntityImpl _value,
    $Res Function(_$UserEntityImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UserEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? firebaseUid = null,
    Object? phone = freezed,
    Object? email = freezed,
    Object? fullName = null,
    Object? avatarUrl = freezed,
    Object? accountTypes = null,
    Object? primaryAccountType = null,
    Object? verificationLevel = null,
    Object? isActive = null,
    Object? isBanned = null,
    Object? lastSeenAt = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$UserEntityImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        firebaseUid: null == firebaseUid
            ? _value.firebaseUid
            : firebaseUid // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: freezed == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String?,
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        fullName: null == fullName
            ? _value.fullName
            : fullName // ignore: cast_nullable_to_non_nullable
                  as String,
        avatarUrl: freezed == avatarUrl
            ? _value.avatarUrl
            : avatarUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        accountTypes: null == accountTypes
            ? _value._accountTypes
            : accountTypes // ignore: cast_nullable_to_non_nullable
                  as List<AccountType>,
        primaryAccountType: null == primaryAccountType
            ? _value.primaryAccountType
            : primaryAccountType // ignore: cast_nullable_to_non_nullable
                  as AccountType,
        verificationLevel: null == verificationLevel
            ? _value.verificationLevel
            : verificationLevel // ignore: cast_nullable_to_non_nullable
                  as VerificationLevel,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
        isBanned: null == isBanned
            ? _value.isBanned
            : isBanned // ignore: cast_nullable_to_non_nullable
                  as bool,
        lastSeenAt: freezed == lastSeenAt
            ? _value.lastSeenAt
            : lastSeenAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$UserEntityImpl extends _UserEntity {
  const _$UserEntityImpl({
    required this.id,
    required this.firebaseUid,
    this.phone,
    this.email,
    required this.fullName,
    this.avatarUrl,
    required final List<AccountType> accountTypes,
    required this.primaryAccountType,
    required this.verificationLevel,
    required this.isActive,
    required this.isBanned,
    this.lastSeenAt,
    required this.createdAt,
  }) : _accountTypes = accountTypes,
       super._();

  @override
  final String id;
  @override
  final String firebaseUid;
  @override
  final String? phone;
  @override
  final String? email;
  @override
  final String fullName;
  @override
  final String? avatarUrl;
  final List<AccountType> _accountTypes;
  @override
  List<AccountType> get accountTypes {
    if (_accountTypes is EqualUnmodifiableListView) return _accountTypes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_accountTypes);
  }

  @override
  final AccountType primaryAccountType;
  @override
  final VerificationLevel verificationLevel;
  @override
  final bool isActive;
  @override
  final bool isBanned;
  @override
  final DateTime? lastSeenAt;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'UserEntity(id: $id, firebaseUid: $firebaseUid, phone: $phone, email: $email, fullName: $fullName, avatarUrl: $avatarUrl, accountTypes: $accountTypes, primaryAccountType: $primaryAccountType, verificationLevel: $verificationLevel, isActive: $isActive, isBanned: $isBanned, lastSeenAt: $lastSeenAt, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.firebaseUid, firebaseUid) ||
                other.firebaseUid == firebaseUid) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            const DeepCollectionEquality().equals(
              other._accountTypes,
              _accountTypes,
            ) &&
            (identical(other.primaryAccountType, primaryAccountType) ||
                other.primaryAccountType == primaryAccountType) &&
            (identical(other.verificationLevel, verificationLevel) ||
                other.verificationLevel == verificationLevel) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isBanned, isBanned) ||
                other.isBanned == isBanned) &&
            (identical(other.lastSeenAt, lastSeenAt) ||
                other.lastSeenAt == lastSeenAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    firebaseUid,
    phone,
    email,
    fullName,
    avatarUrl,
    const DeepCollectionEquality().hash(_accountTypes),
    primaryAccountType,
    verificationLevel,
    isActive,
    isBanned,
    lastSeenAt,
    createdAt,
  );

  /// Create a copy of UserEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserEntityImplCopyWith<_$UserEntityImpl> get copyWith =>
      __$$UserEntityImplCopyWithImpl<_$UserEntityImpl>(this, _$identity);
}

abstract class _UserEntity extends UserEntity {
  const factory _UserEntity({
    required final String id,
    required final String firebaseUid,
    final String? phone,
    final String? email,
    required final String fullName,
    final String? avatarUrl,
    required final List<AccountType> accountTypes,
    required final AccountType primaryAccountType,
    required final VerificationLevel verificationLevel,
    required final bool isActive,
    required final bool isBanned,
    final DateTime? lastSeenAt,
    required final DateTime createdAt,
  }) = _$UserEntityImpl;
  const _UserEntity._() : super._();

  @override
  String get id;
  @override
  String get firebaseUid;
  @override
  String? get phone;
  @override
  String? get email;
  @override
  String get fullName;
  @override
  String? get avatarUrl;
  @override
  List<AccountType> get accountTypes;
  @override
  AccountType get primaryAccountType;
  @override
  VerificationLevel get verificationLevel;
  @override
  bool get isActive;
  @override
  bool get isBanned;
  @override
  DateTime? get lastSeenAt;
  @override
  DateTime get createdAt;

  /// Create a copy of UserEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserEntityImplCopyWith<_$UserEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
