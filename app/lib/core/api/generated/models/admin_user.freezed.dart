// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminUser {

 String get id; String get email; String get firstName; String get lastName; AdminUserRole get role; AdminUserStatus get status;/// ro or en.
 String get locale;/// When the account signed up.
 DateTime get createdAt; DateTime? get emailVerifiedAt;/// The later of the last login and the last session renewal.
 DateTime? get lastActiveAt;/// Coach accounts only; the number of ACTIVE and PAUSED clients.
 int? get clientCount;/// Client accounts only; null without an ACTIVE or PAUSED relationship.
 AdminCurrentCoach? get currentCoach;
/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminUserCopyWith<AdminUser> get copyWith => _$AdminUserCopyWithImpl<AdminUser>(this as AdminUser, _$identity);

  /// Serializes this AdminUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.emailVerifiedAt, _this.emailVerifiedAt) || other.emailVerifiedAt == _this.emailVerifiedAt)&&(identical(other.lastActiveAt, _this.lastActiveAt) || other.lastActiveAt == _this.lastActiveAt)&&(identical(other.clientCount, _this.clientCount) || other.clientCount == _this.clientCount)&&(identical(other.currentCoach, _this.currentCoach) || other.currentCoach == _this.currentCoach));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminUser;
  return Object.hash(runtimeType,_this.id,_this.email,_this.firstName,_this.lastName,_this.role,_this.status,_this.locale,_this.createdAt,_this.emailVerifiedAt,_this.lastActiveAt,_this.clientCount,_this.currentCoach);
}

@override
String toString() {
  final _this = this as AdminUser;
  return 'AdminUser(id: ${_this.id}, email: ${_this.email}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, role: ${_this.role}, status: ${_this.status}, locale: ${_this.locale}, createdAt: ${_this.createdAt}, emailVerifiedAt: ${_this.emailVerifiedAt}, lastActiveAt: ${_this.lastActiveAt}, clientCount: ${_this.clientCount}, currentCoach: ${_this.currentCoach})';
}


}

/// @nodoc
abstract mixin class $AdminUserCopyWith<$Res>  {
  factory $AdminUserCopyWith(AdminUser value, $Res Function(AdminUser) _then) = _$AdminUserCopyWithImpl;
@useResult
$Res call({
 String id, String email, String firstName, String lastName, AdminUserRole role, AdminUserStatus status, String locale, DateTime createdAt, DateTime? emailVerifiedAt, DateTime? lastActiveAt, int? clientCount, AdminCurrentCoach? currentCoach
});


$AdminCurrentCoachCopyWith<$Res>? get currentCoach;

}
/// @nodoc
class _$AdminUserCopyWithImpl<$Res>
    implements $AdminUserCopyWith<$Res> {
  _$AdminUserCopyWithImpl(this._self, this._then);

  final AdminUser _self;
  final $Res Function(AdminUser) _then;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? role = null,Object? status = null,Object? locale = null,Object? createdAt = null,Object? emailVerifiedAt = freezed,Object? lastActiveAt = freezed,Object? clientCount = freezed,Object? currentCoach = freezed,}) {
  return _then(AdminUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AdminUserRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminUserStatus,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastActiveAt: freezed == lastActiveAt ? _self.lastActiveAt : lastActiveAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientCount: freezed == clientCount ? _self.clientCount : clientCount // ignore: cast_nullable_to_non_nullable
as int?,currentCoach: freezed == currentCoach ? _self.currentCoach : currentCoach // ignore: cast_nullable_to_non_nullable
as AdminCurrentCoach?,
  ));
}
/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminCurrentCoachCopyWith<$Res>? get currentCoach {
    if (_self.currentCoach == null) {
    return null;
  }

  return $AdminCurrentCoachCopyWith<$Res>(_self.currentCoach!, (value) {
    return _then(_self.copyWith(currentCoach: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminUser].
extension AdminUserPatterns on AdminUser {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminUser value)  $default,){
final _that = this;
switch (_that) {
case _AdminUser():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminUser value)?  $default,){
final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String email,  String firstName,  String lastName,  AdminUserRole role,  AdminUserStatus status,  String locale,  DateTime createdAt,  DateTime? emailVerifiedAt,  DateTime? lastActiveAt,  int? clientCount,  AdminCurrentCoach? currentCoach)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.role,_that.status,_that.locale,_that.createdAt,_that.emailVerifiedAt,_that.lastActiveAt,_that.clientCount,_that.currentCoach);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String email,  String firstName,  String lastName,  AdminUserRole role,  AdminUserStatus status,  String locale,  DateTime createdAt,  DateTime? emailVerifiedAt,  DateTime? lastActiveAt,  int? clientCount,  AdminCurrentCoach? currentCoach)  $default,) {final _that = this;
switch (_that) {
case _AdminUser():
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.role,_that.status,_that.locale,_that.createdAt,_that.emailVerifiedAt,_that.lastActiveAt,_that.clientCount,_that.currentCoach);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String email,  String firstName,  String lastName,  AdminUserRole role,  AdminUserStatus status,  String locale,  DateTime createdAt,  DateTime? emailVerifiedAt,  DateTime? lastActiveAt,  int? clientCount,  AdminCurrentCoach? currentCoach)?  $default,) {final _that = this;
switch (_that) {
case _AdminUser() when $default != null:
return $default(_that.id,_that.email,_that.firstName,_that.lastName,_that.role,_that.status,_that.locale,_that.createdAt,_that.emailVerifiedAt,_that.lastActiveAt,_that.clientCount,_that.currentCoach);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminUser implements AdminUser {
  const _AdminUser({required this.id, required this.email, required this.firstName, required this.lastName, required this.role, required this.status, required this.locale, required this.createdAt, this.emailVerifiedAt, this.lastActiveAt, this.clientCount, this.currentCoach});
  factory _AdminUser.fromJson(Map<String, dynamic> json) => _$AdminUserFromJson(json);

@override final  String id;
@override final  String email;
@override final  String firstName;
@override final  String lastName;
@override final  AdminUserRole role;
@override final  AdminUserStatus status;
/// ro or en.
@override final  String locale;
/// When the account signed up.
@override final  DateTime createdAt;
@override final  DateTime? emailVerifiedAt;
/// The later of the last login and the last session renewal.
@override final  DateTime? lastActiveAt;
/// Coach accounts only; the number of ACTIVE and PAUSED clients.
@override final  int? clientCount;
/// Client accounts only; null without an ACTIVE or PAUSED relationship.
@override final  AdminCurrentCoach? currentCoach;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminUserCopyWith<_AdminUser> get copyWith => __$AdminUserCopyWithImpl<_AdminUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminUser&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.lastActiveAt, lastActiveAt) || other.lastActiveAt == lastActiveAt)&&(identical(other.clientCount, clientCount) || other.clientCount == clientCount)&&(identical(other.currentCoach, currentCoach) || other.currentCoach == currentCoach));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,firstName,lastName,role,status,locale,createdAt,emailVerifiedAt,lastActiveAt,clientCount,currentCoach);
}

@override
String toString() {
    return 'AdminUser(id: $id, email: $email, firstName: $firstName, lastName: $lastName, role: $role, status: $status, locale: $locale, createdAt: $createdAt, emailVerifiedAt: $emailVerifiedAt, lastActiveAt: $lastActiveAt, clientCount: $clientCount, currentCoach: $currentCoach)';
}


}

/// @nodoc
abstract mixin class _$AdminUserCopyWith<$Res> implements $AdminUserCopyWith<$Res> {
  factory _$AdminUserCopyWith(_AdminUser value, $Res Function(_AdminUser) _then) = __$AdminUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String email, String firstName, String lastName, AdminUserRole role, AdminUserStatus status, String locale, DateTime createdAt, DateTime? emailVerifiedAt, DateTime? lastActiveAt, int? clientCount, AdminCurrentCoach? currentCoach
});


@override $AdminCurrentCoachCopyWith<$Res>? get currentCoach;

}
/// @nodoc
class __$AdminUserCopyWithImpl<$Res>
    implements _$AdminUserCopyWith<$Res> {
  __$AdminUserCopyWithImpl(this._self, this._then);

  final _AdminUser _self;
  final $Res Function(_AdminUser) _then;

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? firstName = null,Object? lastName = null,Object? role = null,Object? status = null,Object? locale = null,Object? createdAt = null,Object? emailVerifiedAt = freezed,Object? lastActiveAt = freezed,Object? clientCount = freezed,Object? currentCoach = freezed,}) {
  return _then(_AdminUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AdminUserRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminUserStatus,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastActiveAt: freezed == lastActiveAt ? _self.lastActiveAt : lastActiveAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientCount: freezed == clientCount ? _self.clientCount : clientCount // ignore: cast_nullable_to_non_nullable
as int?,currentCoach: freezed == currentCoach ? _self.currentCoach : currentCoach // ignore: cast_nullable_to_non_nullable
as AdminCurrentCoach?,
  ));
}

/// Create a copy of AdminUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminCurrentCoachCopyWith<$Res>? get currentCoach {
    if (_self.currentCoach == null) {
    return null;
  }

  return $AdminCurrentCoachCopyWith<$Res>(_self.currentCoach!, (value) {
    return _then(_self.copyWith(currentCoach: value));
  });
}
}

// dart format on
