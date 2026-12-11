// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_workout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewWorkout {

 ClientWorkoutSummary get workout; List<ExerciseLine> get exercises;/// Exercises beyond the first 3.
 int get moreExercises;
/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewWorkoutCopyWith<OverviewWorkout> get copyWith => _$OverviewWorkoutCopyWithImpl<OverviewWorkout>(this as OverviewWorkout, _$identity);

  /// Serializes this OverviewWorkout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewWorkout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewWorkout&&(identical(other.workout, _this.workout) || other.workout == _this.workout)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.moreExercises, _this.moreExercises) || other.moreExercises == _this.moreExercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewWorkout;
  return Object.hash(runtimeType,_this.workout,const DeepCollectionEquality().hash(_this.exercises),_this.moreExercises);
}

@override
String toString() {
  final _this = this as OverviewWorkout;
  return 'OverviewWorkout(workout: ${_this.workout}, exercises: ${_this.exercises}, moreExercises: ${_this.moreExercises})';
}


}

/// @nodoc
abstract mixin class $OverviewWorkoutCopyWith<$Res>  {
  factory $OverviewWorkoutCopyWith(OverviewWorkout value, $Res Function(OverviewWorkout) _then) = _$OverviewWorkoutCopyWithImpl;
@useResult
$Res call({
 ClientWorkoutSummary workout, List<ExerciseLine> exercises, int moreExercises
});


$ClientWorkoutSummaryCopyWith<$Res> get workout;

}
/// @nodoc
class _$OverviewWorkoutCopyWithImpl<$Res>
    implements $OverviewWorkoutCopyWith<$Res> {
  _$OverviewWorkoutCopyWithImpl(this._self, this._then);

  final OverviewWorkout _self;
  final $Res Function(OverviewWorkout) _then;

/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? workout = null,Object? exercises = null,Object? moreExercises = null,}) {
  return _then(OverviewWorkout(
workout: null == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ExerciseLine>,moreExercises: null == moreExercises ? _self.moreExercises : moreExercises // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res> get workout {
  
  return $ClientWorkoutSummaryCopyWith<$Res>(_self.workout, (value) {
    return _then(_self.copyWith(workout: value));
  });
}
}


/// Adds pattern-matching-related methods to [OverviewWorkout].
extension OverviewWorkoutPatterns on OverviewWorkout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewWorkout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewWorkout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewWorkout value)  $default,){
final _that = this;
switch (_that) {
case _OverviewWorkout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewWorkout value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewWorkout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClientWorkoutSummary workout,  List<ExerciseLine> exercises,  int moreExercises)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewWorkout() when $default != null:
return $default(_that.workout,_that.exercises,_that.moreExercises);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClientWorkoutSummary workout,  List<ExerciseLine> exercises,  int moreExercises)  $default,) {final _that = this;
switch (_that) {
case _OverviewWorkout():
return $default(_that.workout,_that.exercises,_that.moreExercises);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClientWorkoutSummary workout,  List<ExerciseLine> exercises,  int moreExercises)?  $default,) {final _that = this;
switch (_that) {
case _OverviewWorkout() when $default != null:
return $default(_that.workout,_that.exercises,_that.moreExercises);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewWorkout implements OverviewWorkout {
  const _OverviewWorkout({required this.workout, required  List<ExerciseLine> exercises, required this.moreExercises}): _exercises = exercises;
  factory _OverviewWorkout.fromJson(Map<String, dynamic> json) => _$OverviewWorkoutFromJson(json);

@override final  ClientWorkoutSummary workout;
 final  List<ExerciseLine> _exercises;
@override List<ExerciseLine> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

/// Exercises beyond the first 3.
@override final  int moreExercises;

/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewWorkoutCopyWith<_OverviewWorkout> get copyWith => __$OverviewWorkoutCopyWithImpl<_OverviewWorkout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewWorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewWorkout&&(identical(other.workout, workout) || other.workout == workout)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.moreExercises, moreExercises) || other.moreExercises == moreExercises));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,workout,const DeepCollectionEquality().hash(_exercises),moreExercises);
}

@override
String toString() {
    return 'OverviewWorkout(workout: $workout, exercises: $exercises, moreExercises: $moreExercises)';
}


}

/// @nodoc
abstract mixin class _$OverviewWorkoutCopyWith<$Res> implements $OverviewWorkoutCopyWith<$Res> {
  factory _$OverviewWorkoutCopyWith(_OverviewWorkout value, $Res Function(_OverviewWorkout) _then) = __$OverviewWorkoutCopyWithImpl;
@override @useResult
$Res call({
 ClientWorkoutSummary workout, List<ExerciseLine> exercises, int moreExercises
});


@override $ClientWorkoutSummaryCopyWith<$Res> get workout;

}
/// @nodoc
class __$OverviewWorkoutCopyWithImpl<$Res>
    implements _$OverviewWorkoutCopyWith<$Res> {
  __$OverviewWorkoutCopyWithImpl(this._self, this._then);

  final _OverviewWorkout _self;
  final $Res Function(_OverviewWorkout) _then;

/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? workout = null,Object? exercises = null,Object? moreExercises = null,}) {
  return _then(_OverviewWorkout(
workout: null == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<ExerciseLine>,moreExercises: null == moreExercises ? _self.moreExercises : moreExercises // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of OverviewWorkout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res> get workout {
  
  return $ClientWorkoutSummaryCopyWith<$Res>(_self.workout, (value) {
    return _then(_self.copyWith(workout: value));
  });
}
}

// dart format on
