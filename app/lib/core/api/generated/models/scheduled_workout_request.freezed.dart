// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scheduled_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScheduledWorkoutRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name;/// 1 to 30 entries, in order.
 List<WorkoutExerciseRequest> get exercises; DateTime get scheduledDate;/// Trimmed; blank is stored as null.
 String? get description;/// Start time as HH:mm (24-hour, the client's wall-clock time). Optional, but only together with durationMinutes.
 String? get startTime;/// Duration in minutes (5 to 600). Optional, but only together with startTime; start plus duration must end by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
 int? get durationMinutes;
/// Create a copy of ScheduledWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduledWorkoutRequestCopyWith<ScheduledWorkoutRequest> get copyWith => _$ScheduledWorkoutRequestCopyWithImpl<ScheduledWorkoutRequest>(this as ScheduledWorkoutRequest, _$identity);

  /// Serializes this ScheduledWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScheduledWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduledWorkoutRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.scheduledDate, _this.scheduledDate) || other.scheduledDate == _this.scheduledDate)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScheduledWorkoutRequest;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.exercises),_this.scheduledDate,_this.description,_this.startTime,_this.durationMinutes);
}

@override
String toString() {
  final _this = this as ScheduledWorkoutRequest;
  return 'ScheduledWorkoutRequest(name: ${_this.name}, exercises: ${_this.exercises}, scheduledDate: ${_this.scheduledDate}, description: ${_this.description}, startTime: ${_this.startTime}, durationMinutes: ${_this.durationMinutes})';
}


}

/// @nodoc
abstract mixin class $ScheduledWorkoutRequestCopyWith<$Res>  {
  factory $ScheduledWorkoutRequestCopyWith(ScheduledWorkoutRequest value, $Res Function(ScheduledWorkoutRequest) _then) = _$ScheduledWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 String name, List<WorkoutExerciseRequest> exercises, DateTime scheduledDate, String? description, String? startTime, int? durationMinutes
});




}
/// @nodoc
class _$ScheduledWorkoutRequestCopyWithImpl<$Res>
    implements $ScheduledWorkoutRequestCopyWith<$Res> {
  _$ScheduledWorkoutRequestCopyWithImpl(this._self, this._then);

  final ScheduledWorkoutRequest _self;
  final $Res Function(ScheduledWorkoutRequest) _then;

/// Create a copy of ScheduledWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? exercises = null,Object? scheduledDate = null,Object? description = freezed,Object? startTime = freezed,Object? durationMinutes = freezed,}) {
  return _then(ScheduledWorkoutRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseRequest>,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduledWorkoutRequest].
extension ScheduledWorkoutRequestPatterns on ScheduledWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduledWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduledWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduledWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<WorkoutExerciseRequest> exercises,  DateTime scheduledDate,  String? description,  String? startTime,  int? durationMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest() when $default != null:
return $default(_that.name,_that.exercises,_that.scheduledDate,_that.description,_that.startTime,_that.durationMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<WorkoutExerciseRequest> exercises,  DateTime scheduledDate,  String? description,  String? startTime,  int? durationMinutes)  $default,) {final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest():
return $default(_that.name,_that.exercises,_that.scheduledDate,_that.description,_that.startTime,_that.durationMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<WorkoutExerciseRequest> exercises,  DateTime scheduledDate,  String? description,  String? startTime,  int? durationMinutes)?  $default,) {final _that = this;
switch (_that) {
case _ScheduledWorkoutRequest() when $default != null:
return $default(_that.name,_that.exercises,_that.scheduledDate,_that.description,_that.startTime,_that.durationMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduledWorkoutRequest implements ScheduledWorkoutRequest {
  const _ScheduledWorkoutRequest({required this.name, required  List<WorkoutExerciseRequest> exercises, required this.scheduledDate, this.description, this.startTime, this.durationMinutes}): _exercises = exercises;
  factory _ScheduledWorkoutRequest.fromJson(Map<String, dynamic> json) => _$ScheduledWorkoutRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
/// 1 to 30 entries, in order.
 final  List<WorkoutExerciseRequest> _exercises;
/// 1 to 30 entries, in order.
@override List<WorkoutExerciseRequest> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

@override final  DateTime scheduledDate;
/// Trimmed; blank is stored as null.
@override final  String? description;
/// Start time as HH:mm (24-hour, the client's wall-clock time). Optional, but only together with durationMinutes.
@override final  String? startTime;
/// Duration in minutes (5 to 600). Optional, but only together with startTime; start plus duration must end by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
@override final  int? durationMinutes;

/// Create a copy of ScheduledWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduledWorkoutRequestCopyWith<_ScheduledWorkoutRequest> get copyWith => __$ScheduledWorkoutRequestCopyWithImpl<_ScheduledWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduledWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduledWorkoutRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.description, description) || other.description == description)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_exercises),scheduledDate,description,startTime,durationMinutes);
}

@override
String toString() {
    return 'ScheduledWorkoutRequest(name: $name, exercises: $exercises, scheduledDate: $scheduledDate, description: $description, startTime: $startTime, durationMinutes: $durationMinutes)';
}


}

/// @nodoc
abstract mixin class _$ScheduledWorkoutRequestCopyWith<$Res> implements $ScheduledWorkoutRequestCopyWith<$Res> {
  factory _$ScheduledWorkoutRequestCopyWith(_ScheduledWorkoutRequest value, $Res Function(_ScheduledWorkoutRequest) _then) = __$ScheduledWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, List<WorkoutExerciseRequest> exercises, DateTime scheduledDate, String? description, String? startTime, int? durationMinutes
});




}
/// @nodoc
class __$ScheduledWorkoutRequestCopyWithImpl<$Res>
    implements _$ScheduledWorkoutRequestCopyWith<$Res> {
  __$ScheduledWorkoutRequestCopyWithImpl(this._self, this._then);

  final _ScheduledWorkoutRequest _self;
  final $Res Function(_ScheduledWorkoutRequest) _then;

/// Create a copy of ScheduledWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? exercises = null,Object? scheduledDate = null,Object? description = freezed,Object? startTime = freezed,Object? durationMinutes = freezed,}) {
  return _then(_ScheduledWorkoutRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseRequest>,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
