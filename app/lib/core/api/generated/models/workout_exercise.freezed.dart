// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_exercise.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutExercise {

 String get exerciseId; String get name; MuscleGroup get primaryMuscleGroup; ExerciseScope get scope;/// True when the coach's own exercise was soft-deleted after being added.
 bool get deleted; List<WorkoutSet> get sets; Equipment? get equipment; int? get supersetGroup; int? get restSeconds; String? get coachNotes;
/// Create a copy of WorkoutExercise
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutExerciseCopyWith<WorkoutExercise> get copyWith => _$WorkoutExerciseCopyWithImpl<WorkoutExercise>(this as WorkoutExercise, _$identity);

  /// Serializes this WorkoutExercise to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutExercise;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutExercise&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.primaryMuscleGroup, _this.primaryMuscleGroup) || other.primaryMuscleGroup == _this.primaryMuscleGroup)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&const DeepCollectionEquality().equals(other.sets, _this.sets)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment)&&(identical(other.supersetGroup, _this.supersetGroup) || other.supersetGroup == _this.supersetGroup)&&(identical(other.restSeconds, _this.restSeconds) || other.restSeconds == _this.restSeconds)&&(identical(other.coachNotes, _this.coachNotes) || other.coachNotes == _this.coachNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutExercise;
  return Object.hash(runtimeType,_this.exerciseId,_this.name,_this.primaryMuscleGroup,_this.scope,_this.deleted,const DeepCollectionEquality().hash(_this.sets),_this.equipment,_this.supersetGroup,_this.restSeconds,_this.coachNotes);
}

@override
String toString() {
  final _this = this as WorkoutExercise;
  return 'WorkoutExercise(exerciseId: ${_this.exerciseId}, name: ${_this.name}, primaryMuscleGroup: ${_this.primaryMuscleGroup}, scope: ${_this.scope}, deleted: ${_this.deleted}, sets: ${_this.sets}, equipment: ${_this.equipment}, supersetGroup: ${_this.supersetGroup}, restSeconds: ${_this.restSeconds}, coachNotes: ${_this.coachNotes})';
}


}

/// @nodoc
abstract mixin class $WorkoutExerciseCopyWith<$Res>  {
  factory $WorkoutExerciseCopyWith(WorkoutExercise value, $Res Function(WorkoutExercise) _then) = _$WorkoutExerciseCopyWithImpl;
@useResult
$Res call({
 String exerciseId, String name, MuscleGroup primaryMuscleGroup, ExerciseScope scope, bool deleted, List<WorkoutSet> sets, Equipment? equipment, int? supersetGroup, int? restSeconds, String? coachNotes
});




}
/// @nodoc
class _$WorkoutExerciseCopyWithImpl<$Res>
    implements $WorkoutExerciseCopyWith<$Res> {
  _$WorkoutExerciseCopyWithImpl(this._self, this._then);

  final WorkoutExercise _self;
  final $Res Function(WorkoutExercise) _then;

/// Create a copy of WorkoutExercise
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? name = null,Object? primaryMuscleGroup = null,Object? scope = null,Object? deleted = null,Object? sets = null,Object? equipment = freezed,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,}) {
  return _then(WorkoutExercise(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExerciseScope,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSet>,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutExercise].
extension WorkoutExercisePatterns on WorkoutExercise {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutExercise value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutExercise() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutExercise value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutExercise():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutExercise value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutExercise() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  String name,  MuscleGroup primaryMuscleGroup,  ExerciseScope scope,  bool deleted,  List<WorkoutSet> sets,  Equipment? equipment,  int? supersetGroup,  int? restSeconds,  String? coachNotes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutExercise() when $default != null:
return $default(_that.exerciseId,_that.name,_that.primaryMuscleGroup,_that.scope,_that.deleted,_that.sets,_that.equipment,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  String name,  MuscleGroup primaryMuscleGroup,  ExerciseScope scope,  bool deleted,  List<WorkoutSet> sets,  Equipment? equipment,  int? supersetGroup,  int? restSeconds,  String? coachNotes)  $default,) {final _that = this;
switch (_that) {
case _WorkoutExercise():
return $default(_that.exerciseId,_that.name,_that.primaryMuscleGroup,_that.scope,_that.deleted,_that.sets,_that.equipment,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  String name,  MuscleGroup primaryMuscleGroup,  ExerciseScope scope,  bool deleted,  List<WorkoutSet> sets,  Equipment? equipment,  int? supersetGroup,  int? restSeconds,  String? coachNotes)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutExercise() when $default != null:
return $default(_that.exerciseId,_that.name,_that.primaryMuscleGroup,_that.scope,_that.deleted,_that.sets,_that.equipment,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutExercise implements WorkoutExercise {
  const _WorkoutExercise({required this.exerciseId, required this.name, required this.primaryMuscleGroup, required this.scope, required this.deleted, required  List<WorkoutSet> sets, this.equipment, this.supersetGroup, this.restSeconds, this.coachNotes}): _sets = sets;
  factory _WorkoutExercise.fromJson(Map<String, dynamic> json) => _$WorkoutExerciseFromJson(json);

@override final  String exerciseId;
@override final  String name;
@override final  MuscleGroup primaryMuscleGroup;
@override final  ExerciseScope scope;
/// True when the coach's own exercise was soft-deleted after being added.
@override final  bool deleted;
 final  List<WorkoutSet> _sets;
@override List<WorkoutSet> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}

@override final  Equipment? equipment;
@override final  int? supersetGroup;
@override final  int? restSeconds;
@override final  String? coachNotes;

/// Create a copy of WorkoutExercise
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutExerciseCopyWith<_WorkoutExercise> get copyWith => __$WorkoutExerciseCopyWithImpl<_WorkoutExercise>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutExerciseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutExercise&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.name, name) || other.name == name)&&(identical(other.primaryMuscleGroup, primaryMuscleGroup) || other.primaryMuscleGroup == primaryMuscleGroup)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&const DeepCollectionEquality().equals(other.sets, _sets)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.supersetGroup, supersetGroup) || other.supersetGroup == supersetGroup)&&(identical(other.restSeconds, restSeconds) || other.restSeconds == restSeconds)&&(identical(other.coachNotes, coachNotes) || other.coachNotes == coachNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,name,primaryMuscleGroup,scope,deleted,const DeepCollectionEquality().hash(_sets),equipment,supersetGroup,restSeconds,coachNotes);
}

@override
String toString() {
    return 'WorkoutExercise(exerciseId: $exerciseId, name: $name, primaryMuscleGroup: $primaryMuscleGroup, scope: $scope, deleted: $deleted, sets: $sets, equipment: $equipment, supersetGroup: $supersetGroup, restSeconds: $restSeconds, coachNotes: $coachNotes)';
}


}

/// @nodoc
abstract mixin class _$WorkoutExerciseCopyWith<$Res> implements $WorkoutExerciseCopyWith<$Res> {
  factory _$WorkoutExerciseCopyWith(_WorkoutExercise value, $Res Function(_WorkoutExercise) _then) = __$WorkoutExerciseCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, String name, MuscleGroup primaryMuscleGroup, ExerciseScope scope, bool deleted, List<WorkoutSet> sets, Equipment? equipment, int? supersetGroup, int? restSeconds, String? coachNotes
});




}
/// @nodoc
class __$WorkoutExerciseCopyWithImpl<$Res>
    implements _$WorkoutExerciseCopyWith<$Res> {
  __$WorkoutExerciseCopyWithImpl(this._self, this._then);

  final _WorkoutExercise _self;
  final $Res Function(_WorkoutExercise) _then;

/// Create a copy of WorkoutExercise
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? name = null,Object? primaryMuscleGroup = null,Object? scope = null,Object? deleted = null,Object? sets = null,Object? equipment = freezed,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,}) {
  return _then(_WorkoutExercise(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExerciseScope,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSet>,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
