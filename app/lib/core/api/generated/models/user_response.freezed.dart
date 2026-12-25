// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserResponse {

 String get id; String get email; UserResponseRole get role; UserResponseStatus get status; String get firstName; String get lastName; UserResponseLocale get locale;/// IANA time zone name.
 String get timezone;/// The current legal texts are not accepted yet; see POST /me/consents. Always false for an ADMIN.
 bool get consentRequired;/// Key of a built-in avatar; null shows initials.
 String? get avatar;/// New email waiting for confirmation from its own address; null when there is none.
 String? get pendingEmail;
/// Create a copy of UserResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserResponseCopyWith<UserResponse> get copyWith => _$UserResponseCopyWithImpl<UserResponse>(this as UserResponse, _$identity);

  /// Serializes this UserResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.consentRequired, _this.consentRequired) || other.consentRequired == _this.consentRequired)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.pendingEmail, _this.pendingEmail) || other.pendingEmail == _this.pendingEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserResponse;
  return Object.hash(runtimeType,_this.id,_this.email,_this.role,_this.status,_this.firstName,_this.lastName,_this.locale,_this.timezone,_this.consentRequired,_this.avatar,_this.pendingEmail);
}

@override
String toString() {
  final _this = this as UserResponse;
  return 'UserResponse(id: ${_this.id}, email: ${_this.email}, role: ${_this.role}, status: ${_this.status}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, locale: ${_this.locale}, timezone: ${_this.timezone}, consentRequired: ${_this.consentRequired}, avatar: ${_this.avatar}, pendingEmail: ${_this.pendingEmail})';
}


}

/// @nodoc
abstract mixin class $UserResponseCopyWith<$Res>  {
  factory $UserResponseCopyWith(UserResponse value, $Res Function(UserResponse) _then) = _$UserResponseCopyWithImpl;
@useResult
$Res call({
 String id, String email, UserResponseRole role, UserResponseStatus status, String firstName, String lastName, UserResponseLocale locale, String timezone, bool consentRequired, String? avatar, String? pendingEmail
});




}
/// @nodoc
class _$UserResponseCopyWithImpl<$Res>
    implements $UserResponseCopyWith<$Res> {
  _$UserResponseCopyWithImpl(this._self, this._then);

  final UserResponse _self;
  final $Res Function(UserResponse) _then;

/// Create a copy of UserResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = null,Object? role = null,Object? status = null,Object? firstName = null,Object? lastName = null,Object? locale = null,Object? timezone = null,Object? consentRequired = null,Object? avatar = freezed,Object? pendingEmail = freezed,}) {
  return _then(UserResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserResponseRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserResponseStatus,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as UserResponseLocale,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,consentRequired: null == consentRequired ? _self.consentRequired : consentRequired // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,pendingEmail: freezed == pendingEmail ? _self.pendingEmail : pendingEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserResponse].
extension UserResponsePatterns on UserResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserResponse value)  $default,){
final _that = this;
switch (_that) {
case _UserResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UserResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String email,  UserResponseRole role,  UserResponseStatus status,  String firstName,  String lastName,  UserResponseLocale locale,  String timezone,  bool consentRequired,  String? avatar,  String? pendingEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserResponse() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.status,_that.firstName,_that.lastName,_that.locale,_that.timezone,_that.consentRequired,_that.avatar,_that.pendingEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String email,  UserResponseRole role,  UserResponseStatus status,  String firstName,  String lastName,  UserResponseLocale locale,  String timezone,  bool consentRequired,  String? avatar,  String? pendingEmail)  $default,) {final _that = this;
switch (_that) {
case _UserResponse():
return $default(_that.id,_that.email,_that.role,_that.status,_that.firstName,_that.lastName,_that.locale,_that.timezone,_that.consentRequired,_that.avatar,_that.pendingEmail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String email,  UserResponseRole role,  UserResponseStatus status,  String firstName,  String lastName,  UserResponseLocale locale,  String timezone,  bool consentRequired,  String? avatar,  String? pendingEmail)?  $default,) {final _that = this;
switch (_that) {
case _UserResponse() when $default != null:
return $default(_that.id,_that.email,_that.role,_that.status,_that.firstName,_that.lastName,_that.locale,_that.timezone,_that.consentRequired,_that.avatar,_that.pendingEmail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserResponse implements UserResponse {
  const _UserResponse({required this.id, required this.email, required this.role, required this.status, required this.firstName, required this.lastName, required this.locale, required this.timezone, required this.consentRequired, this.avatar, this.pendingEmail});
  factory _UserResponse.fromJson(Map<String, dynamic> json) => _$UserResponseFromJson(json);

@override final  String id;
@override final  String email;
@override final  UserResponseRole role;
@override final  UserResponseStatus status;
@override final  String firstName;
@override final  String lastName;
@override final  UserResponseLocale locale;
/// IANA time zone name.
@override final  String timezone;
/// The current legal texts are not accepted yet; see POST /me/consents. Always false for an ADMIN.
@override final  bool consentRequired;
/// Key of a built-in avatar; null shows initials.
@override final  String? avatar;
/// New email waiting for confirmation from its own address; null when there is none.
@override final  String? pendingEmail;

/// Create a copy of UserResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserResponseCopyWith<_UserResponse> get copyWith => __$UserResponseCopyWithImpl<_UserResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.consentRequired, consentRequired) || other.consentRequired == consentRequired)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.pendingEmail, pendingEmail) || other.pendingEmail == pendingEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,role,status,firstName,lastName,locale,timezone,consentRequired,avatar,pendingEmail);
}

@override
String toString() {
    return 'UserResponse(id: $id, email: $email, role: $role, status: $status, firstName: $firstName, lastName: $lastName, locale: $locale, timezone: $timezone, consentRequired: $consentRequired, avatar: $avatar, pendingEmail: $pendingEmail)';
}


}

/// @nodoc
abstract mixin class _$UserResponseCopyWith<$Res> implements $UserResponseCopyWith<$Res> {
  factory _$UserResponseCopyWith(_UserResponse value, $Res Function(_UserResponse) _then) = __$UserResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String email, UserResponseRole role, UserResponseStatus status, String firstName, String lastName, UserResponseLocale locale, String timezone, bool consentRequired, String? avatar, String? pendingEmail
});




}
/// @nodoc
class __$UserResponseCopyWithImpl<$Res>
    implements _$UserResponseCopyWith<$Res> {
  __$UserResponseCopyWithImpl(this._self, this._then);

  final _UserResponse _self;
  final $Res Function(_UserResponse) _then;

/// Create a copy of UserResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = null,Object? role = null,Object? status = null,Object? firstName = null,Object? lastName = null,Object? locale = null,Object? timezone = null,Object? consentRequired = null,Object? avatar = freezed,Object? pendingEmail = freezed,}) {
  return _then(_UserResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserResponseRole,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as UserResponseStatus,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as UserResponseLocale,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,consentRequired: null == consentRequired ? _self.consentRequired : consentRequired // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,pendingEmail: freezed == pendingEmail ? _self.pendingEmail : pendingEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
