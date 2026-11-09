// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_workout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlanWorkout {

 String get id; String get name; List<WorkoutExercise> get exercises; DateTime get createdAt; DateTime get updatedAt; String get planId; String get planName; int get dayIndex; WorkoutStatus get status; DateTime? get startedAt; DateTime? get completedAt;/// The client's skip reason or finishing comment.
 String? get clientNotes;/// The client's perceived exertion, 1-10.
 int? get perceivedExertion;/// The client's rating, 1-5.
 int? get rating;/// True for a PLANNED workout dated before the client's today.
 bool get missed; String? get description;
/// Create a copy of PlanWorkout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanWorkoutCopyWith<PlanWorkout> get copyWith => _$PlanWorkoutCopyWithImpl<PlanWorkout>(this as PlanWorkout, _$identity);

  /// Serializes this PlanWorkout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanWorkout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanWorkout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.clientNotes, _this.clientNotes) || other.clientNotes == _this.clientNotes)&&(identical(other.perceivedExertion, _this.perceivedExertion) || other.perceivedExertion == _this.perceivedExertion)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanWorkout;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.exercises),_this.createdAt,_this.updatedAt,_this.planId,_this.planName,_this.dayIndex,_this.status,_this.startedAt,_this.completedAt,_this.clientNotes,_this.perceivedExertion,_this.rating,_this.missed,_this.description);
}

@override
String toString() {
  final _this = this as PlanWorkout;
  return 'PlanWorkout(id: ${_this.id}, name: ${_this.name}, exercises: ${_this.exercises}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, planId: ${_this.planId}, planName: ${_this.planName}, dayIndex: ${_this.dayIndex}, status: ${_this.status}, startedAt: ${_this.startedAt}, completedAt: ${_this.completedAt}, clientNotes: ${_this.clientNotes}, perceivedExertion: ${_this.perceivedExertion}, rating: ${_this.rating}, missed: ${_this.missed}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $PlanWorkoutCopyWith<$Res>  {
  factory $PlanWorkoutCopyWith(PlanWorkout value, $Res Function(PlanWorkout) _then) = _$PlanWorkoutCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<WorkoutExercise> exercises, DateTime createdAt, DateTime updatedAt, String planId, String planName, int dayIndex, WorkoutStatus status, DateTime? startedAt, DateTime? completedAt, String? clientNotes, int? perceivedExertion, int? rating, bool missed, String? description
});




}
/// @nodoc
class _$PlanWorkoutCopyWithImpl<$Res>
    implements $PlanWorkoutCopyWith<$Res> {
  _$PlanWorkoutCopyWithImpl(this._self, this._then);

  final PlanWorkout _self;
  final $Res Function(PlanWorkout) _then;

/// Create a copy of PlanWorkout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? createdAt = null,Object? updatedAt = null,Object? planId = null,Object? planName = null,Object? dayIndex = null,Object? status = null,Object? startedAt = freezed,Object? completedAt = freezed,Object? clientNotes = freezed,Object? perceivedExertion = freezed,Object? rating = freezed,Object? missed = null,Object? description = freezed,}) {
  return _then(PlanWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExercise>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientNotes: freezed == clientNotes ? _self.clientNotes : clientNotes // ignore: cast_nullable_to_non_nullable
as String?,perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanWorkout].
extension PlanWorkoutPatterns on PlanWorkout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanWorkout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanWorkout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanWorkout value)  $default,){
final _that = this;
switch (_that) {
case _PlanWorkout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanWorkout value)?  $default,){
final _that = this;
switch (_that) {
case _PlanWorkout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String planId,  String planName,  int dayIndex,  WorkoutStatus status,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanWorkout() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.planId,_that.planName,_that.dayIndex,_that.status,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String planId,  String planName,  int dayIndex,  WorkoutStatus status,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)  $default,) {final _that = this;
switch (_that) {
case _PlanWorkout():
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.planId,_that.planName,_that.dayIndex,_that.status,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String planId,  String planName,  int dayIndex,  WorkoutStatus status,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _PlanWorkout() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.planId,_that.planName,_that.dayIndex,_that.status,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanWorkout implements PlanWorkout {
  const _PlanWorkout({required this.id, required this.name, required  List<WorkoutExercise> exercises, required this.createdAt, required this.updatedAt, required this.planId, required this.planName, required this.dayIndex, required this.status, required this.startedAt, required this.completedAt, required this.clientNotes, required this.perceivedExertion, required this.rating, required this.missed, this.description}): _exercises = exercises;
  factory _PlanWorkout.fromJson(Map<String, dynamic> json) => _$PlanWorkoutFromJson(json);

@override final  String id;
@override final  String name;
 final  List<WorkoutExercise> _exercises;
@override List<WorkoutExercise> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String planId;
@override final  String planName;
@override final  int dayIndex;
@override final  WorkoutStatus status;
@override final  DateTime? startedAt;
@override final  DateTime? completedAt;
/// The client's skip reason or finishing comment.
@override final  String? clientNotes;
/// The client's perceived exertion, 1-10.
@override final  int? perceivedExertion;
/// The client's rating, 1-5.
@override final  int? rating;
/// True for a PLANNED workout dated before the client's today.
@override final  bool missed;
@override final  String? description;

/// Create a copy of PlanWorkout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanWorkoutCopyWith<_PlanWorkout> get copyWith => __$PlanWorkoutCopyWithImpl<_PlanWorkout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanWorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanWorkout&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.status, status) || other.status == status)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.clientNotes, clientNotes) || other.clientNotes == clientNotes)&&(identical(other.perceivedExertion, perceivedExertion) || other.perceivedExertion == perceivedExertion)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_exercises),createdAt,updatedAt,planId,planName,dayIndex,status,startedAt,completedAt,clientNotes,perceivedExertion,rating,missed,description);
}

@override
String toString() {
    return 'PlanWorkout(id: $id, name: $name, exercises: $exercises, createdAt: $createdAt, updatedAt: $updatedAt, planId: $planId, planName: $planName, dayIndex: $dayIndex, status: $status, startedAt: $startedAt, completedAt: $completedAt, clientNotes: $clientNotes, perceivedExertion: $perceivedExertion, rating: $rating, missed: $missed, description: $description)';
}


}

/// @nodoc
abstract mixin class _$PlanWorkoutCopyWith<$Res> implements $PlanWorkoutCopyWith<$Res> {
  factory _$PlanWorkoutCopyWith(_PlanWorkout value, $Res Function(_PlanWorkout) _then) = __$PlanWorkoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<WorkoutExercise> exercises, DateTime createdAt, DateTime updatedAt, String planId, String planName, int dayIndex, WorkoutStatus status, DateTime? startedAt, DateTime? completedAt, String? clientNotes, int? perceivedExertion, int? rating, bool missed, String? description
});




}
/// @nodoc
class __$PlanWorkoutCopyWithImpl<$Res>
    implements _$PlanWorkoutCopyWith<$Res> {
  __$PlanWorkoutCopyWithImpl(this._self, this._then);

  final _PlanWorkout _self;
  final $Res Function(_PlanWorkout) _then;

/// Create a copy of PlanWorkout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? createdAt = null,Object? updatedAt = null,Object? planId = null,Object? planName = null,Object? dayIndex = null,Object? status = null,Object? startedAt = freezed,Object? completedAt = freezed,Object? clientNotes = freezed,Object? perceivedExertion = freezed,Object? rating = freezed,Object? missed = null,Object? description = freezed,}) {
  return _then(_PlanWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExercise>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,clientNotes: freezed == clientNotes ? _self.clientNotes : clientNotes // ignore: cast_nullable_to_non_nullable
as String?,perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
