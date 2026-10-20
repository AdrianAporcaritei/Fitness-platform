// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_set_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutSetRequest {

 SetType get setType; int get reps;/// Rounded to 2 decimals.
 num? get weightKg; num? get rpe;
/// Create a copy of WorkoutSetRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSetRequestCopyWith<WorkoutSetRequest> get copyWith => _$WorkoutSetRequestCopyWithImpl<WorkoutSetRequest>(this as WorkoutSetRequest, _$identity);

  /// Serializes this WorkoutSetRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutSetRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSetRequest&&(identical(other.setType, _this.setType) || other.setType == _this.setType)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.rpe, _this.rpe) || other.rpe == _this.rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutSetRequest;
  return Object.hash(runtimeType,_this.setType,_this.reps,_this.weightKg,_this.rpe);
}

@override
String toString() {
  final _this = this as WorkoutSetRequest;
  return 'WorkoutSetRequest(setType: ${_this.setType}, reps: ${_this.reps}, weightKg: ${_this.weightKg}, rpe: ${_this.rpe})';
}


}

/// @nodoc
abstract mixin class $WorkoutSetRequestCopyWith<$Res>  {
  factory $WorkoutSetRequestCopyWith(WorkoutSetRequest value, $Res Function(WorkoutSetRequest) _then) = _$WorkoutSetRequestCopyWithImpl;
@useResult
$Res call({
 SetType setType, int reps, num? weightKg, num? rpe
});




}
/// @nodoc
class _$WorkoutSetRequestCopyWithImpl<$Res>
    implements $WorkoutSetRequestCopyWith<$Res> {
  _$WorkoutSetRequestCopyWithImpl(this._self, this._then);

  final WorkoutSetRequest _self;
  final $Res Function(WorkoutSetRequest) _then;

/// Create a copy of WorkoutSetRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? setType = null,Object? reps = null,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(WorkoutSetRequest(
setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSetRequest].
extension WorkoutSetRequestPatterns on WorkoutSetRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSetRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSetRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSetRequest value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSetRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSetRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SetType setType,  int reps,  num? weightKg,  num? rpe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSetRequest() when $default != null:
return $default(_that.setType,_that.reps,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SetType setType,  int reps,  num? weightKg,  num? rpe)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetRequest():
return $default(_that.setType,_that.reps,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SetType setType,  int reps,  num? weightKg,  num? rpe)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSetRequest() when $default != null:
return $default(_that.setType,_that.reps,_that.weightKg,_that.rpe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutSetRequest implements WorkoutSetRequest {
  const _WorkoutSetRequest({required this.setType, required this.reps, this.weightKg, this.rpe});
  factory _WorkoutSetRequest.fromJson(Map<String, dynamic> json) => _$WorkoutSetRequestFromJson(json);

@override final  SetType setType;
@override final  int reps;
/// Rounded to 2 decimals.
@override final  num? weightKg;
@override final  num? rpe;

/// Create a copy of WorkoutSetRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSetRequestCopyWith<_WorkoutSetRequest> get copyWith => __$WorkoutSetRequestCopyWithImpl<_WorkoutSetRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutSetRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSetRequest&&(identical(other.setType, setType) || other.setType == setType)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.rpe, rpe) || other.rpe == rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,setType,reps,weightKg,rpe);
}

@override
String toString() {
    return 'WorkoutSetRequest(setType: $setType, reps: $reps, weightKg: $weightKg, rpe: $rpe)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSetRequestCopyWith<$Res> implements $WorkoutSetRequestCopyWith<$Res> {
  factory _$WorkoutSetRequestCopyWith(_WorkoutSetRequest value, $Res Function(_WorkoutSetRequest) _then) = __$WorkoutSetRequestCopyWithImpl;
@override @useResult
$Res call({
 SetType setType, int reps, num? weightKg, num? rpe
});




}
/// @nodoc
class __$WorkoutSetRequestCopyWithImpl<$Res>
    implements _$WorkoutSetRequestCopyWith<$Res> {
  __$WorkoutSetRequestCopyWithImpl(this._self, this._then);

  final _WorkoutSetRequest _self;
  final $Res Function(_WorkoutSetRequest) _then;

/// Create a copy of WorkoutSetRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? setType = null,Object? reps = null,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(_WorkoutSetRequest(
setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
