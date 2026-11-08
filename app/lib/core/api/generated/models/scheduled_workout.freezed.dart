// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scheduled_workout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduledWorkout {

 String get id; String get name; List<WorkoutExercise> get exercises; DateTime get createdAt; DateTime get updatedAt; String get clientId; String get clientFirstName; String get clientLastName; DateTime get scheduledDate;/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
 String? get startTime;/// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
 int? get durationMinutes;/// IANA time zone id from the client's account (for example Europe/Bucharest); startTime is wall-clock time in this zone.
 String get clientTimezone; WorkoutStatus get status; CurrentRelationshipStatus get relationshipStatus;/// The client plan this workout belongs to; null for a plain booking.
 String? get planId; String? get planName;/// Position in the plan (0 is the first Monday); null for a plain booking.
 int? get dayIndex; DateTime? get startedAt; DateTime? get completedAt;/// The client's skip reason or finishing comment.
 String? get clientNotes;/// The client's perceived exertion, 1-10.
 int? get perceivedExertion;/// The client's rating, 1-5.
 int? get rating;/// True for a PLANNED workout dated before the client's today.
 bool get missed; String? get description;
/// Create a copy of ScheduledWorkout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduledWorkoutCopyWith<ScheduledWorkout> get copyWith => _$ScheduledWorkoutCopyWithImpl<ScheduledWorkout>(this as ScheduledWorkout, _$identity);

  /// Serializes this ScheduledWorkout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScheduledWorkout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduledWorkout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.clientFirstName, _this.clientFirstName) || other.clientFirstName == _this.clientFirstName)&&(identical(other.clientLastName, _this.clientLastName) || other.clientLastName == _this.clientLastName)&&(identical(other.scheduledDate, _this.scheduledDate) || other.scheduledDate == _this.scheduledDate)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.clientTimezone, _this.clientTimezone) || other.clientTimezone == _this.clientTimezone)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.relationshipStatus, _this.relationshipStatus) || other.relationshipStatus == _this.relationshipStatus)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.clientNotes, _this.clientNotes) || other.clientNotes == _this.clientNotes)&&(identical(other.perceivedExertion, _this.perceivedExertion) || other.perceivedExertion == _this.perceivedExertion)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScheduledWorkout;
  return Object.hashAll([runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.exercises),_this.createdAt,_this.updatedAt,_this.clientId,_this.clientFirstName,_this.clientLastName,_this.scheduledDate,_this.startTime,_this.durationMinutes,_this.clientTimezone,_this.status,_this.relationshipStatus,_this.planId,_this.planName,_this.dayIndex,_this.startedAt,_this.completedAt,_this.clientNotes,_this.perceivedExertion,_this.rating,_this.missed,_this.description]);
}

@override
String toString() {
  final _this = this as ScheduledWorkout;
  return 'ScheduledWorkout(id: ${_this.id}, name: ${_this.name}, exercises: ${_this.exercises}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, clientId: ${_this.clientId}, clientFirstName: ${_this.clientFirstName}, clientLastName: ${_this.clientLastName}, scheduledDate: ${_this.scheduledDate}, startTime: ${_this.startTime}, durationMinutes: ${_this.durationMinutes}, clientTimezone: ${_this.clientTimezone}, status: ${_this.status}, relationshipStatus: ${_this.relationshipStatus}, planId: ${_this.planId}, planName: ${_this.planName}, dayIndex: ${_this.dayIndex}, startedAt: ${_this.startedAt}, completedAt: ${_this.completedAt}, clientNotes: ${_this.clientNotes}, perceivedExertion: ${_this.perceivedExertion}, rating: ${_this.rating}, missed: ${_this.missed}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $ScheduledWorkoutCopyWith<$Res>  {
  factory $ScheduledWorkoutCopyWith(ScheduledWorkout value, $Res Function(ScheduledWorkout) _then) = _$ScheduledWorkoutCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<WorkoutExercise> exercises, DateTime createdAt, DateTime updatedAt, String clientId, String clientFirstName, String clientLastName, DateTime scheduledDate, String? startTime, int? durationMinutes, String clientTimezone, WorkoutStatus status, CurrentRelationshipStatus relationshipStatus, String? planId, String? planName, int? dayIndex, DateTime? startedAt, DateTime? completedAt, String? clientNotes, int? perceivedExertion, int? rating, bool missed, String? description
});




}
/// @nodoc
class _$ScheduledWorkoutCopyWithImpl<$Res>
    implements $ScheduledWorkoutCopyWith<$Res> {
  _$ScheduledWorkoutCopyWithImpl(this._self, this._then);

  final ScheduledWorkout _self;
  final $Res Function(ScheduledWorkout) _then;

/// Create a copy of ScheduledWorkout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? createdAt = null,Object? updatedAt = null,Object? clientId = null,Object? clientFirstName = null,Object? clientLastName = null,Object? scheduledDate = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? clientTimezone = null,Object? status = null,Object? relationshipStatus = null,Object? planId = freezed,Object? planName = freezed,Object? dayIndex = freezed,Object? startedAt = freezed,Object? completedAt = freezed,Object? clientNotes = freezed,Object? perceivedExertion = freezed,Object? rating = freezed,Object? missed = null,Object? description = freezed,}) {
  return _then(ScheduledWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExercise>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientFirstName: null == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String,clientLastName: null == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,clientTimezone: null == clientTimezone ? _self.clientTimezone : clientTimezone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [ScheduledWorkout].
extension ScheduledWorkoutPatterns on ScheduledWorkout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduledWorkout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduledWorkout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduledWorkout value)  $default,){
final _that = this;
switch (_that) {
case _ScheduledWorkout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduledWorkout value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduledWorkout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String clientId,  String clientFirstName,  String clientLastName,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  String clientTimezone,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduledWorkout() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.clientTimezone,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String clientId,  String clientFirstName,  String clientLastName,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  String clientTimezone,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)  $default,) {final _that = this;
switch (_that) {
case _ScheduledWorkout():
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.clientTimezone,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<WorkoutExercise> exercises,  DateTime createdAt,  DateTime updatedAt,  String clientId,  String clientFirstName,  String clientLastName,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  String clientTimezone,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  DateTime? startedAt,  DateTime? completedAt,  String? clientNotes,  int? perceivedExertion,  int? rating,  bool missed,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _ScheduledWorkout() when $default != null:
return $default(_that.id,_that.name,_that.exercises,_that.createdAt,_that.updatedAt,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.clientTimezone,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.startedAt,_that.completedAt,_that.clientNotes,_that.perceivedExertion,_that.rating,_that.missed,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduledWorkout implements ScheduledWorkout {
  const _ScheduledWorkout({required this.id, required this.name, required  List<WorkoutExercise> exercises, required this.createdAt, required this.updatedAt, required this.clientId, required this.clientFirstName, required this.clientLastName, required this.scheduledDate, required this.startTime, required this.durationMinutes, required this.clientTimezone, required this.status, required this.relationshipStatus, required this.planId, required this.planName, required this.dayIndex, required this.startedAt, required this.completedAt, required this.clientNotes, required this.perceivedExertion, required this.rating, required this.missed, this.description}): _exercises = exercises;
  factory _ScheduledWorkout.fromJson(Map<String, dynamic> json) => _$ScheduledWorkoutFromJson(json);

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
@override final  String clientId;
@override final  String clientFirstName;
@override final  String clientLastName;
@override final  DateTime scheduledDate;
/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
@override final  String? startTime;
/// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
@override final  int? durationMinutes;
/// IANA time zone id from the client's account (for example Europe/Bucharest); startTime is wall-clock time in this zone.
@override final  String clientTimezone;
@override final  WorkoutStatus status;
@override final  CurrentRelationshipStatus relationshipStatus;
/// The client plan this workout belongs to; null for a plain booking.
@override final  String? planId;
@override final  String? planName;
/// Position in the plan (0 is the first Monday); null for a plain booking.
@override final  int? dayIndex;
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

/// Create a copy of ScheduledWorkout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduledWorkoutCopyWith<_ScheduledWorkout> get copyWith => __$ScheduledWorkoutCopyWithImpl<_ScheduledWorkout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduledWorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduledWorkout&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientFirstName, clientFirstName) || other.clientFirstName == clientFirstName)&&(identical(other.clientLastName, clientLastName) || other.clientLastName == clientLastName)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.clientTimezone, clientTimezone) || other.clientTimezone == clientTimezone)&&(identical(other.status, status) || other.status == status)&&(identical(other.relationshipStatus, relationshipStatus) || other.relationshipStatus == relationshipStatus)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.clientNotes, clientNotes) || other.clientNotes == clientNotes)&&(identical(other.perceivedExertion, perceivedExertion) || other.perceivedExertion == perceivedExertion)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,const DeepCollectionEquality().hash(_exercises),createdAt,updatedAt,clientId,clientFirstName,clientLastName,scheduledDate,startTime,durationMinutes,clientTimezone,status,relationshipStatus,planId,planName,dayIndex,startedAt,completedAt,clientNotes,perceivedExertion,rating,missed,description]);
}

@override
String toString() {
    return 'ScheduledWorkout(id: $id, name: $name, exercises: $exercises, createdAt: $createdAt, updatedAt: $updatedAt, clientId: $clientId, clientFirstName: $clientFirstName, clientLastName: $clientLastName, scheduledDate: $scheduledDate, startTime: $startTime, durationMinutes: $durationMinutes, clientTimezone: $clientTimezone, status: $status, relationshipStatus: $relationshipStatus, planId: $planId, planName: $planName, dayIndex: $dayIndex, startedAt: $startedAt, completedAt: $completedAt, clientNotes: $clientNotes, perceivedExertion: $perceivedExertion, rating: $rating, missed: $missed, description: $description)';
}


}

/// @nodoc
abstract mixin class _$ScheduledWorkoutCopyWith<$Res> implements $ScheduledWorkoutCopyWith<$Res> {
  factory _$ScheduledWorkoutCopyWith(_ScheduledWorkout value, $Res Function(_ScheduledWorkout) _then) = __$ScheduledWorkoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<WorkoutExercise> exercises, DateTime createdAt, DateTime updatedAt, String clientId, String clientFirstName, String clientLastName, DateTime scheduledDate, String? startTime, int? durationMinutes, String clientTimezone, WorkoutStatus status, CurrentRelationshipStatus relationshipStatus, String? planId, String? planName, int? dayIndex, DateTime? startedAt, DateTime? completedAt, String? clientNotes, int? perceivedExertion, int? rating, bool missed, String? description
});




}
/// @nodoc
class __$ScheduledWorkoutCopyWithImpl<$Res>
    implements _$ScheduledWorkoutCopyWith<$Res> {
  __$ScheduledWorkoutCopyWithImpl(this._self, this._then);

  final _ScheduledWorkout _self;
  final $Res Function(_ScheduledWorkout) _then;

/// Create a copy of ScheduledWorkout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? exercises = null,Object? createdAt = null,Object? updatedAt = null,Object? clientId = null,Object? clientFirstName = null,Object? clientLastName = null,Object? scheduledDate = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? clientTimezone = null,Object? status = null,Object? relationshipStatus = null,Object? planId = freezed,Object? planName = freezed,Object? dayIndex = freezed,Object? startedAt = freezed,Object? completedAt = freezed,Object? clientNotes = freezed,Object? perceivedExertion = freezed,Object? rating = freezed,Object? missed = null,Object? description = freezed,}) {
  return _then(_ScheduledWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExercise>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientFirstName: null == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String,clientLastName: null == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,clientTimezone: null == clientTimezone ? _self.clientTimezone : clientTimezone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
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
