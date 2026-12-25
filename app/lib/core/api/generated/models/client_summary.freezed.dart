// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientSummary {

 String get id; String get firstName; String get lastName; String get email;/// The caller coach's relationship; null when the caller is the client.
 ClientSummaryRelationshipStatus? get relationshipStatus; bool get canWrite; String? get avatar;
/// Create a copy of ClientSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientSummaryCopyWith<ClientSummary> get copyWith => _$ClientSummaryCopyWithImpl<ClientSummary>(this as ClientSummary, _$identity);

  /// Serializes this ClientSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.relationshipStatus, _this.relationshipStatus) || other.relationshipStatus == _this.relationshipStatus)&&(identical(other.canWrite, _this.canWrite) || other.canWrite == _this.canWrite)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientSummary;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.email,_this.relationshipStatus,_this.canWrite,_this.avatar);
}

@override
String toString() {
  final _this = this as ClientSummary;
  return 'ClientSummary(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, relationshipStatus: ${_this.relationshipStatus}, canWrite: ${_this.canWrite}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $ClientSummaryCopyWith<$Res>  {
  factory $ClientSummaryCopyWith(ClientSummary value, $Res Function(ClientSummary) _then) = _$ClientSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, String lastName, String email, ClientSummaryRelationshipStatus? relationshipStatus, bool canWrite, String? avatar
});




}
/// @nodoc
class _$ClientSummaryCopyWithImpl<$Res>
    implements $ClientSummaryCopyWith<$Res> {
  _$ClientSummaryCopyWithImpl(this._self, this._then);

  final ClientSummary _self;
  final $Res Function(ClientSummary) _then;

/// Create a copy of ClientSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? relationshipStatus = freezed,Object? canWrite = null,Object? avatar = freezed,}) {
  return _then(ClientSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,relationshipStatus: freezed == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as ClientSummaryRelationshipStatus?,canWrite: null == canWrite ? _self.canWrite : canWrite // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientSummary].
extension ClientSummaryPatterns on ClientSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientSummary value)  $default,){
final _that = this;
switch (_that) {
case _ClientSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ClientSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String email,  ClientSummaryRelationshipStatus? relationshipStatus,  bool canWrite,  String? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientSummary() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.relationshipStatus,_that.canWrite,_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String email,  ClientSummaryRelationshipStatus? relationshipStatus,  bool canWrite,  String? avatar)  $default,) {final _that = this;
switch (_that) {
case _ClientSummary():
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.relationshipStatus,_that.canWrite,_that.avatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  String lastName,  String email,  ClientSummaryRelationshipStatus? relationshipStatus,  bool canWrite,  String? avatar)?  $default,) {final _that = this;
switch (_that) {
case _ClientSummary() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.relationshipStatus,_that.canWrite,_that.avatar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientSummary implements ClientSummary {
  const _ClientSummary({required this.id, required this.firstName, required this.lastName, required this.email, required this.relationshipStatus, required this.canWrite, this.avatar});
  factory _ClientSummary.fromJson(Map<String, dynamic> json) => _$ClientSummaryFromJson(json);

@override final  String id;
@override final  String firstName;
@override final  String lastName;
@override final  String email;
/// The caller coach's relationship; null when the caller is the client.
@override final  ClientSummaryRelationshipStatus? relationshipStatus;
@override final  bool canWrite;
@override final  String? avatar;

/// Create a copy of ClientSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientSummaryCopyWith<_ClientSummary> get copyWith => __$ClientSummaryCopyWithImpl<_ClientSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.relationshipStatus, relationshipStatus) || other.relationshipStatus == relationshipStatus)&&(identical(other.canWrite, canWrite) || other.canWrite == canWrite)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,email,relationshipStatus,canWrite,avatar);
}

@override
String toString() {
    return 'ClientSummary(id: $id, firstName: $firstName, lastName: $lastName, email: $email, relationshipStatus: $relationshipStatus, canWrite: $canWrite, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$ClientSummaryCopyWith<$Res> implements $ClientSummaryCopyWith<$Res> {
  factory _$ClientSummaryCopyWith(_ClientSummary value, $Res Function(_ClientSummary) _then) = __$ClientSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, String lastName, String email, ClientSummaryRelationshipStatus? relationshipStatus, bool canWrite, String? avatar
});




}
/// @nodoc
class __$ClientSummaryCopyWithImpl<$Res>
    implements _$ClientSummaryCopyWith<$Res> {
  __$ClientSummaryCopyWithImpl(this._self, this._then);

  final _ClientSummary _self;
  final $Res Function(_ClientSummary) _then;

/// Create a copy of ClientSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? relationshipStatus = freezed,Object? canWrite = null,Object? avatar = freezed,}) {
  return _then(_ClientSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,relationshipStatus: freezed == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as ClientSummaryRelationshipStatus?,canWrite: null == canWrite ? _self.canWrite : canWrite // ignore: cast_nullable_to_non_nullable
as bool,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
