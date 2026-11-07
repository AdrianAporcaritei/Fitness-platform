// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_plan_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddPlanWorkoutRequest {

/// One of the coach's library workouts.
 String get libraryWorkoutId;/// Within the plan's weeks.
 int get dayIndex;
/// Create a copy of AddPlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddPlanWorkoutRequestCopyWith<AddPlanWorkoutRequest> get copyWith => _$AddPlanWorkoutRequestCopyWithImpl<AddPlanWorkoutRequest>(this as AddPlanWorkoutRequest, _$identity);

  /// Serializes this AddPlanWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddPlanWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddPlanWorkoutRequest&&(identical(other.libraryWorkoutId, _this.libraryWorkoutId) || other.libraryWorkoutId == _this.libraryWorkoutId)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddPlanWorkoutRequest;
  return Object.hash(runtimeType,_this.libraryWorkoutId,_this.dayIndex);
}

@override
String toString() {
  final _this = this as AddPlanWorkoutRequest;
  return 'AddPlanWorkoutRequest(libraryWorkoutId: ${_this.libraryWorkoutId}, dayIndex: ${_this.dayIndex})';
}


}

/// @nodoc
abstract mixin class $AddPlanWorkoutRequestCopyWith<$Res>  {
  factory $AddPlanWorkoutRequestCopyWith(AddPlanWorkoutRequest value, $Res Function(AddPlanWorkoutRequest) _then) = _$AddPlanWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 String libraryWorkoutId, int dayIndex
});




}
/// @nodoc
class _$AddPlanWorkoutRequestCopyWithImpl<$Res>
    implements $AddPlanWorkoutRequestCopyWith<$Res> {
  _$AddPlanWorkoutRequestCopyWithImpl(this._self, this._then);

  final AddPlanWorkoutRequest _self;
  final $Res Function(AddPlanWorkoutRequest) _then;

/// Create a copy of AddPlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? libraryWorkoutId = null,Object? dayIndex = null,}) {
  return _then(AddPlanWorkoutRequest(
libraryWorkoutId: null == libraryWorkoutId ? _self.libraryWorkoutId : libraryWorkoutId // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AddPlanWorkoutRequest].
extension AddPlanWorkoutRequestPatterns on AddPlanWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddPlanWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddPlanWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddPlanWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String libraryWorkoutId,  int dayIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest() when $default != null:
return $default(_that.libraryWorkoutId,_that.dayIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String libraryWorkoutId,  int dayIndex)  $default,) {final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest():
return $default(_that.libraryWorkoutId,_that.dayIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String libraryWorkoutId,  int dayIndex)?  $default,) {final _that = this;
switch (_that) {
case _AddPlanWorkoutRequest() when $default != null:
return $default(_that.libraryWorkoutId,_that.dayIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddPlanWorkoutRequest implements AddPlanWorkoutRequest {
  const _AddPlanWorkoutRequest({required this.libraryWorkoutId, required this.dayIndex});
  factory _AddPlanWorkoutRequest.fromJson(Map<String, dynamic> json) => _$AddPlanWorkoutRequestFromJson(json);

/// One of the coach's library workouts.
@override final  String libraryWorkoutId;
/// Within the plan's weeks.
@override final  int dayIndex;

/// Create a copy of AddPlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddPlanWorkoutRequestCopyWith<_AddPlanWorkoutRequest> get copyWith => __$AddPlanWorkoutRequestCopyWithImpl<_AddPlanWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddPlanWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddPlanWorkoutRequest&&(identical(other.libraryWorkoutId, libraryWorkoutId) || other.libraryWorkoutId == libraryWorkoutId)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,libraryWorkoutId,dayIndex);
}

@override
String toString() {
    return 'AddPlanWorkoutRequest(libraryWorkoutId: $libraryWorkoutId, dayIndex: $dayIndex)';
}


}

/// @nodoc
abstract mixin class _$AddPlanWorkoutRequestCopyWith<$Res> implements $AddPlanWorkoutRequestCopyWith<$Res> {
  factory _$AddPlanWorkoutRequestCopyWith(_AddPlanWorkoutRequest value, $Res Function(_AddPlanWorkoutRequest) _then) = __$AddPlanWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String libraryWorkoutId, int dayIndex
});




}
/// @nodoc
class __$AddPlanWorkoutRequestCopyWithImpl<$Res>
    implements _$AddPlanWorkoutRequestCopyWith<$Res> {
  __$AddPlanWorkoutRequestCopyWithImpl(this._self, this._then);

  final _AddPlanWorkoutRequest _self;
  final $Res Function(_AddPlanWorkoutRequest) _then;

/// Create a copy of AddPlanWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? libraryWorkoutId = null,Object? dayIndex = null,}) {
  return _then(_AddPlanWorkoutRequest(
libraryWorkoutId: null == libraryWorkoutId ? _self.libraryWorkoutId : libraryWorkoutId // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
