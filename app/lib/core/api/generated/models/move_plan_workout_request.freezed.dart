// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'move_plan_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MovePlanWorkoutRequest {

/// Within the plan's weeks.
 int get dayIndex;
/// Create a copy of MovePlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovePlanWorkoutRequestCopyWith<MovePlanWorkoutRequest> get copyWith => _$MovePlanWorkoutRequestCopyWithImpl<MovePlanWorkoutRequest>(this as MovePlanWorkoutRequest, _$identity);

  /// Serializes this MovePlanWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MovePlanWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovePlanWorkoutRequest&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MovePlanWorkoutRequest;
  return Object.hash(runtimeType,_this.dayIndex);
}

@override
String toString() {
  final _this = this as MovePlanWorkoutRequest;
  return 'MovePlanWorkoutRequest(dayIndex: ${_this.dayIndex})';
}


}

/// @nodoc
abstract mixin class $MovePlanWorkoutRequestCopyWith<$Res>  {
  factory $MovePlanWorkoutRequestCopyWith(MovePlanWorkoutRequest value, $Res Function(MovePlanWorkoutRequest) _then) = _$MovePlanWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 int dayIndex
});




}
/// @nodoc
class _$MovePlanWorkoutRequestCopyWithImpl<$Res>
    implements $MovePlanWorkoutRequestCopyWith<$Res> {
  _$MovePlanWorkoutRequestCopyWithImpl(this._self, this._then);

  final MovePlanWorkoutRequest _self;
  final $Res Function(MovePlanWorkoutRequest) _then;

/// Create a copy of MovePlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayIndex = null,}) {
  return _then(MovePlanWorkoutRequest(
dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MovePlanWorkoutRequest].
extension MovePlanWorkoutRequestPatterns on MovePlanWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MovePlanWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MovePlanWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MovePlanWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dayIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest() when $default != null:
return $default(_that.dayIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dayIndex)  $default,) {final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest():
return $default(_that.dayIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dayIndex)?  $default,) {final _that = this;
switch (_that) {
case _MovePlanWorkoutRequest() when $default != null:
return $default(_that.dayIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MovePlanWorkoutRequest implements MovePlanWorkoutRequest {
  const _MovePlanWorkoutRequest({required this.dayIndex});
  factory _MovePlanWorkoutRequest.fromJson(Map<String, dynamic> json) => _$MovePlanWorkoutRequestFromJson(json);

/// Within the plan's weeks.
@override final  int dayIndex;

/// Create a copy of MovePlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovePlanWorkoutRequestCopyWith<_MovePlanWorkoutRequest> get copyWith => __$MovePlanWorkoutRequestCopyWithImpl<_MovePlanWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovePlanWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovePlanWorkoutRequest&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dayIndex);
}

@override
String toString() {
    return 'MovePlanWorkoutRequest(dayIndex: $dayIndex)';
}


}

/// @nodoc
abstract mixin class _$MovePlanWorkoutRequestCopyWith<$Res> implements $MovePlanWorkoutRequestCopyWith<$Res> {
  factory _$MovePlanWorkoutRequestCopyWith(_MovePlanWorkoutRequest value, $Res Function(_MovePlanWorkoutRequest) _then) = __$MovePlanWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 int dayIndex
});




}
/// @nodoc
class __$MovePlanWorkoutRequestCopyWithImpl<$Res>
    implements _$MovePlanWorkoutRequestCopyWith<$Res> {
  __$MovePlanWorkoutRequestCopyWithImpl(this._self, this._then);

  final _MovePlanWorkoutRequest _self;
  final $Res Function(_MovePlanWorkoutRequest) _then;

/// Create a copy of MovePlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayIndex = null,}) {
  return _then(_MovePlanWorkoutRequest(
dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
