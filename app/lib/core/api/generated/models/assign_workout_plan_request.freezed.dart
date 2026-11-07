// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assign_workout_plan_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssignWorkoutPlanRequest {

/// An ACTIVE client of the coach.
 String get clientId;/// Must be a Monday.
 DateTime get startDate;
/// Create a copy of AssignWorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignWorkoutPlanRequestCopyWith<AssignWorkoutPlanRequest> get copyWith => _$AssignWorkoutPlanRequestCopyWithImpl<AssignWorkoutPlanRequest>(this as AssignWorkoutPlanRequest, _$identity);

  /// Serializes this AssignWorkoutPlanRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssignWorkoutPlanRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssignWorkoutPlanRequest&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssignWorkoutPlanRequest;
  return Object.hash(runtimeType,_this.clientId,_this.startDate);
}

@override
String toString() {
  final _this = this as AssignWorkoutPlanRequest;
  return 'AssignWorkoutPlanRequest(clientId: ${_this.clientId}, startDate: ${_this.startDate})';
}


}

/// @nodoc
abstract mixin class $AssignWorkoutPlanRequestCopyWith<$Res>  {
  factory $AssignWorkoutPlanRequestCopyWith(AssignWorkoutPlanRequest value, $Res Function(AssignWorkoutPlanRequest) _then) = _$AssignWorkoutPlanRequestCopyWithImpl;
@useResult
$Res call({
 String clientId, DateTime startDate
});




}
/// @nodoc
class _$AssignWorkoutPlanRequestCopyWithImpl<$Res>
    implements $AssignWorkoutPlanRequestCopyWith<$Res> {
  _$AssignWorkoutPlanRequestCopyWithImpl(this._self, this._then);

  final AssignWorkoutPlanRequest _self;
  final $Res Function(AssignWorkoutPlanRequest) _then;

/// Create a copy of AssignWorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? startDate = null,}) {
  return _then(AssignWorkoutPlanRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AssignWorkoutPlanRequest].
extension AssignWorkoutPlanRequestPatterns on AssignWorkoutPlanRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssignWorkoutPlanRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssignWorkoutPlanRequest value)  $default,){
final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssignWorkoutPlanRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientId,  DateTime startDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest() when $default != null:
return $default(_that.clientId,_that.startDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientId,  DateTime startDate)  $default,) {final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest():
return $default(_that.clientId,_that.startDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientId,  DateTime startDate)?  $default,) {final _that = this;
switch (_that) {
case _AssignWorkoutPlanRequest() when $default != null:
return $default(_that.clientId,_that.startDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssignWorkoutPlanRequest implements AssignWorkoutPlanRequest {
  const _AssignWorkoutPlanRequest({required this.clientId, required this.startDate});
  factory _AssignWorkoutPlanRequest.fromJson(Map<String, dynamic> json) => _$AssignWorkoutPlanRequestFromJson(json);

/// An ACTIVE client of the coach.
@override final  String clientId;
/// Must be a Monday.
@override final  DateTime startDate;

/// Create a copy of AssignWorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignWorkoutPlanRequestCopyWith<_AssignWorkoutPlanRequest> get copyWith => __$AssignWorkoutPlanRequestCopyWithImpl<_AssignWorkoutPlanRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignWorkoutPlanRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssignWorkoutPlanRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.startDate, startDate) || other.startDate == startDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientId,startDate);
}

@override
String toString() {
    return 'AssignWorkoutPlanRequest(clientId: $clientId, startDate: $startDate)';
}


}

/// @nodoc
abstract mixin class _$AssignWorkoutPlanRequestCopyWith<$Res> implements $AssignWorkoutPlanRequestCopyWith<$Res> {
  factory _$AssignWorkoutPlanRequestCopyWith(_AssignWorkoutPlanRequest value, $Res Function(_AssignWorkoutPlanRequest) _then) = __$AssignWorkoutPlanRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientId, DateTime startDate
});




}
/// @nodoc
class __$AssignWorkoutPlanRequestCopyWithImpl<$Res>
    implements _$AssignWorkoutPlanRequestCopyWith<$Res> {
  __$AssignWorkoutPlanRequestCopyWithImpl(this._self, this._then);

  final _AssignWorkoutPlanRequest _self;
  final $Res Function(_AssignWorkoutPlanRequest) _then;

/// Create a copy of AssignWorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? startDate = null,}) {
  return _then(_AssignWorkoutPlanRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
