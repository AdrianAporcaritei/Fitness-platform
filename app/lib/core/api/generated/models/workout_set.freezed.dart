// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_set.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutSet {

 SetType get setType; int get reps;/// Reps the client logged; null until the set is ticked.
 int? get actualReps; num? get actualWeightKg; num? get actualRpe;/// When the client ticked the set; null while not done.
 DateTime? get completedAt; num? get weightKg; num? get rpe;
/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutSetCopyWith<WorkoutSet> get copyWith => _$WorkoutSetCopyWithImpl<WorkoutSet>(this as WorkoutSet, _$identity);

  /// Serializes this WorkoutSet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutSet&&(identical(other.setType, _this.setType) || other.setType == _this.setType)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.actualReps, _this.actualReps) || other.actualReps == _this.actualReps)&&(identical(other.actualWeightKg, _this.actualWeightKg) || other.actualWeightKg == _this.actualWeightKg)&&(identical(other.actualRpe, _this.actualRpe) || other.actualRpe == _this.actualRpe)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.rpe, _this.rpe) || other.rpe == _this.rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutSet;
  return Object.hash(runtimeType,_this.setType,_this.reps,_this.actualReps,_this.actualWeightKg,_this.actualRpe,_this.completedAt,_this.weightKg,_this.rpe);
}

@override
String toString() {
  final _this = this as WorkoutSet;
  return 'WorkoutSet(setType: ${_this.setType}, reps: ${_this.reps}, actualReps: ${_this.actualReps}, actualWeightKg: ${_this.actualWeightKg}, actualRpe: ${_this.actualRpe}, completedAt: ${_this.completedAt}, weightKg: ${_this.weightKg}, rpe: ${_this.rpe})';
}


}

/// @nodoc
abstract mixin class $WorkoutSetCopyWith<$Res>  {
  factory $WorkoutSetCopyWith(WorkoutSet value, $Res Function(WorkoutSet) _then) = _$WorkoutSetCopyWithImpl;
@useResult
$Res call({
 SetType setType, int reps, int? actualReps, num? actualWeightKg, num? actualRpe, DateTime? completedAt, num? weightKg, num? rpe
});




}
/// @nodoc
class _$WorkoutSetCopyWithImpl<$Res>
    implements $WorkoutSetCopyWith<$Res> {
  _$WorkoutSetCopyWithImpl(this._self, this._then);

  final WorkoutSet _self;
  final $Res Function(WorkoutSet) _then;

/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? setType = null,Object? reps = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,Object? completedAt = freezed,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(WorkoutSet(
setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutSet].
extension WorkoutSetPatterns on WorkoutSet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutSet value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutSet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutSet value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SetType setType,  int reps,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt,  num? weightKg,  num? rpe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
return $default(_that.setType,_that.reps,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SetType setType,  int reps,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt,  num? weightKg,  num? rpe)  $default,) {final _that = this;
switch (_that) {
case _WorkoutSet():
return $default(_that.setType,_that.reps,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SetType setType,  int reps,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt,  num? weightKg,  num? rpe)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutSet() when $default != null:
return $default(_that.setType,_that.reps,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt,_that.weightKg,_that.rpe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutSet implements WorkoutSet {
  const _WorkoutSet({required this.setType, required this.reps, required this.actualReps, required this.actualWeightKg, required this.actualRpe, required this.completedAt, this.weightKg, this.rpe});
  factory _WorkoutSet.fromJson(Map<String, dynamic> json) => _$WorkoutSetFromJson(json);

@override final  SetType setType;
@override final  int reps;
/// Reps the client logged; null until the set is ticked.
@override final  int? actualReps;
@override final  num? actualWeightKg;
@override final  num? actualRpe;
/// When the client ticked the set; null while not done.
@override final  DateTime? completedAt;
@override final  num? weightKg;
@override final  num? rpe;

/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutSetCopyWith<_WorkoutSet> get copyWith => __$WorkoutSetCopyWithImpl<_WorkoutSet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutSetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutSet&&(identical(other.setType, setType) || other.setType == setType)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.actualReps, actualReps) || other.actualReps == actualReps)&&(identical(other.actualWeightKg, actualWeightKg) || other.actualWeightKg == actualWeightKg)&&(identical(other.actualRpe, actualRpe) || other.actualRpe == actualRpe)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.rpe, rpe) || other.rpe == rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,setType,reps,actualReps,actualWeightKg,actualRpe,completedAt,weightKg,rpe);
}

@override
String toString() {
    return 'WorkoutSet(setType: $setType, reps: $reps, actualReps: $actualReps, actualWeightKg: $actualWeightKg, actualRpe: $actualRpe, completedAt: $completedAt, weightKg: $weightKg, rpe: $rpe)';
}


}

/// @nodoc
abstract mixin class _$WorkoutSetCopyWith<$Res> implements $WorkoutSetCopyWith<$Res> {
  factory _$WorkoutSetCopyWith(_WorkoutSet value, $Res Function(_WorkoutSet) _then) = __$WorkoutSetCopyWithImpl;
@override @useResult
$Res call({
 SetType setType, int reps, int? actualReps, num? actualWeightKg, num? actualRpe, DateTime? completedAt, num? weightKg, num? rpe
});




}
/// @nodoc
class __$WorkoutSetCopyWithImpl<$Res>
    implements _$WorkoutSetCopyWith<$Res> {
  __$WorkoutSetCopyWithImpl(this._self, this._then);

  final _WorkoutSet _self;
  final $Res Function(_WorkoutSet) _then;

/// Create a copy of WorkoutSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? setType = null,Object? reps = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,Object? completedAt = freezed,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(_WorkoutSet(
setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
