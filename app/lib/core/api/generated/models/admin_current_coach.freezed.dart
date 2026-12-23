// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_current_coach.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminCurrentCoach {

 String get id; String get firstName; String get lastName; AdminRelationshipStatus get relationshipStatus;
/// Create a copy of AdminCurrentCoach
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminCurrentCoachCopyWith<AdminCurrentCoach> get copyWith => _$AdminCurrentCoachCopyWithImpl<AdminCurrentCoach>(this as AdminCurrentCoach, _$identity);

  /// Serializes this AdminCurrentCoach to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminCurrentCoach;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminCurrentCoach&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.relationshipStatus, _this.relationshipStatus) || other.relationshipStatus == _this.relationshipStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminCurrentCoach;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.relationshipStatus);
}

@override
String toString() {
  final _this = this as AdminCurrentCoach;
  return 'AdminCurrentCoach(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, relationshipStatus: ${_this.relationshipStatus})';
}


}

/// @nodoc
abstract mixin class $AdminCurrentCoachCopyWith<$Res>  {
  factory $AdminCurrentCoachCopyWith(AdminCurrentCoach value, $Res Function(AdminCurrentCoach) _then) = _$AdminCurrentCoachCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, String lastName, AdminRelationshipStatus relationshipStatus
});




}
/// @nodoc
class _$AdminCurrentCoachCopyWithImpl<$Res>
    implements $AdminCurrentCoachCopyWith<$Res> {
  _$AdminCurrentCoachCopyWithImpl(this._self, this._then);

  final AdminCurrentCoach _self;
  final $Res Function(AdminCurrentCoach) _then;

/// Create a copy of AdminCurrentCoach
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? relationshipStatus = null,}) {
  return _then(AdminCurrentCoach(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as AdminRelationshipStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminCurrentCoach].
extension AdminCurrentCoachPatterns on AdminCurrentCoach {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminCurrentCoach value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminCurrentCoach() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminCurrentCoach value)  $default,){
final _that = this;
switch (_that) {
case _AdminCurrentCoach():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminCurrentCoach value)?  $default,){
final _that = this;
switch (_that) {
case _AdminCurrentCoach() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  AdminRelationshipStatus relationshipStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminCurrentCoach() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.relationshipStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  AdminRelationshipStatus relationshipStatus)  $default,) {final _that = this;
switch (_that) {
case _AdminCurrentCoach():
return $default(_that.id,_that.firstName,_that.lastName,_that.relationshipStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  String lastName,  AdminRelationshipStatus relationshipStatus)?  $default,) {final _that = this;
switch (_that) {
case _AdminCurrentCoach() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.relationshipStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminCurrentCoach implements AdminCurrentCoach {
  const _AdminCurrentCoach({required this.id, required this.firstName, required this.lastName, required this.relationshipStatus});
  factory _AdminCurrentCoach.fromJson(Map<String, dynamic> json) => _$AdminCurrentCoachFromJson(json);

@override final  String id;
@override final  String firstName;
@override final  String lastName;
@override final  AdminRelationshipStatus relationshipStatus;

/// Create a copy of AdminCurrentCoach
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminCurrentCoachCopyWith<_AdminCurrentCoach> get copyWith => __$AdminCurrentCoachCopyWithImpl<_AdminCurrentCoach>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminCurrentCoachToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminCurrentCoach&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.relationshipStatus, relationshipStatus) || other.relationshipStatus == relationshipStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,relationshipStatus);
}

@override
String toString() {
    return 'AdminCurrentCoach(id: $id, firstName: $firstName, lastName: $lastName, relationshipStatus: $relationshipStatus)';
}


}

/// @nodoc
abstract mixin class _$AdminCurrentCoachCopyWith<$Res> implements $AdminCurrentCoachCopyWith<$Res> {
  factory _$AdminCurrentCoachCopyWith(_AdminCurrentCoach value, $Res Function(_AdminCurrentCoach) _then) = __$AdminCurrentCoachCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, String lastName, AdminRelationshipStatus relationshipStatus
});




}
/// @nodoc
class __$AdminCurrentCoachCopyWithImpl<$Res>
    implements _$AdminCurrentCoachCopyWith<$Res> {
  __$AdminCurrentCoachCopyWithImpl(this._self, this._then);

  final _AdminCurrentCoach _self;
  final $Res Function(_AdminCurrentCoach) _then;

/// Create a copy of AdminCurrentCoach
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? relationshipStatus = null,}) {
  return _then(_AdminCurrentCoach(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as AdminRelationshipStatus,
  ));
}


}

// dart format on
