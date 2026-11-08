// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calendar_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CalendarEntry {

 String get id; DateTime get date;/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
 String? get startTime;/// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
 int? get durationMinutes; String get workoutName; String get clientId; String get clientFirstName; String get clientLastName; WorkoutStatus get status; CurrentRelationshipStatus get relationshipStatus;/// The client plan this workout belongs to; null for a plain booking.
 String? get planId; String? get planName;/// Position in the plan (0 is the first Monday); null for a plain booking.
 int? get dayIndex;/// True for a PLANNED workout dated before the client's today.
 bool get missed;/// The client's rating, 1-5.
 int? get rating;
/// Create a copy of CalendarEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarEntryCopyWith<CalendarEntry> get copyWith => _$CalendarEntryCopyWithImpl<CalendarEntry>(this as CalendarEntry, _$identity);

  /// Serializes this CalendarEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.workoutName, _this.workoutName) || other.workoutName == _this.workoutName)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.clientFirstName, _this.clientFirstName) || other.clientFirstName == _this.clientFirstName)&&(identical(other.clientLastName, _this.clientLastName) || other.clientLastName == _this.clientLastName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.relationshipStatus, _this.relationshipStatus) || other.relationshipStatus == _this.relationshipStatus)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.rating, _this.rating) || other.rating == _this.rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarEntry;
  return Object.hash(runtimeType,_this.id,_this.date,_this.startTime,_this.durationMinutes,_this.workoutName,_this.clientId,_this.clientFirstName,_this.clientLastName,_this.status,_this.relationshipStatus,_this.planId,_this.planName,_this.dayIndex,_this.missed,_this.rating);
}

@override
String toString() {
  final _this = this as CalendarEntry;
  return 'CalendarEntry(id: ${_this.id}, date: ${_this.date}, startTime: ${_this.startTime}, durationMinutes: ${_this.durationMinutes}, workoutName: ${_this.workoutName}, clientId: ${_this.clientId}, clientFirstName: ${_this.clientFirstName}, clientLastName: ${_this.clientLastName}, status: ${_this.status}, relationshipStatus: ${_this.relationshipStatus}, planId: ${_this.planId}, planName: ${_this.planName}, dayIndex: ${_this.dayIndex}, missed: ${_this.missed}, rating: ${_this.rating})';
}


}

/// @nodoc
abstract mixin class $CalendarEntryCopyWith<$Res>  {
  factory $CalendarEntryCopyWith(CalendarEntry value, $Res Function(CalendarEntry) _then) = _$CalendarEntryCopyWithImpl;
@useResult
$Res call({
 String id, DateTime date, String? startTime, int? durationMinutes, String workoutName, String clientId, String clientFirstName, String clientLastName, WorkoutStatus status, CurrentRelationshipStatus relationshipStatus, String? planId, String? planName, int? dayIndex, bool missed, int? rating
});




}
/// @nodoc
class _$CalendarEntryCopyWithImpl<$Res>
    implements $CalendarEntryCopyWith<$Res> {
  _$CalendarEntryCopyWithImpl(this._self, this._then);

  final CalendarEntry _self;
  final $Res Function(CalendarEntry) _then;

/// Create a copy of CalendarEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? date = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? workoutName = null,Object? clientId = null,Object? clientFirstName = null,Object? clientLastName = null,Object? status = null,Object? relationshipStatus = null,Object? planId = freezed,Object? planName = freezed,Object? dayIndex = freezed,Object? missed = null,Object? rating = freezed,}) {
  return _then(CalendarEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,workoutName: null == workoutName ? _self.workoutName : workoutName // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientFirstName: null == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String,clientLastName: null == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarEntry].
extension CalendarEntryPatterns on CalendarEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarEntry value)  $default,){
final _that = this;
switch (_that) {
case _CalendarEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime date,  String? startTime,  int? durationMinutes,  String workoutName,  String clientId,  String clientFirstName,  String clientLastName,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  bool missed,  int? rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarEntry() when $default != null:
return $default(_that.id,_that.date,_that.startTime,_that.durationMinutes,_that.workoutName,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.missed,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime date,  String? startTime,  int? durationMinutes,  String workoutName,  String clientId,  String clientFirstName,  String clientLastName,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  bool missed,  int? rating)  $default,) {final _that = this;
switch (_that) {
case _CalendarEntry():
return $default(_that.id,_that.date,_that.startTime,_that.durationMinutes,_that.workoutName,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.missed,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime date,  String? startTime,  int? durationMinutes,  String workoutName,  String clientId,  String clientFirstName,  String clientLastName,  WorkoutStatus status,  CurrentRelationshipStatus relationshipStatus,  String? planId,  String? planName,  int? dayIndex,  bool missed,  int? rating)?  $default,) {final _that = this;
switch (_that) {
case _CalendarEntry() when $default != null:
return $default(_that.id,_that.date,_that.startTime,_that.durationMinutes,_that.workoutName,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.status,_that.relationshipStatus,_that.planId,_that.planName,_that.dayIndex,_that.missed,_that.rating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CalendarEntry implements CalendarEntry {
  const _CalendarEntry({required this.id, required this.date, required this.startTime, required this.durationMinutes, required this.workoutName, required this.clientId, required this.clientFirstName, required this.clientLastName, required this.status, required this.relationshipStatus, required this.planId, required this.planName, required this.dayIndex, required this.missed, required this.rating});
  factory _CalendarEntry.fromJson(Map<String, dynamic> json) => _$CalendarEntryFromJson(json);

@override final  String id;
@override final  DateTime date;
/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
@override final  String? startTime;
/// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
@override final  int? durationMinutes;
@override final  String workoutName;
@override final  String clientId;
@override final  String clientFirstName;
@override final  String clientLastName;
@override final  WorkoutStatus status;
@override final  CurrentRelationshipStatus relationshipStatus;
/// The client plan this workout belongs to; null for a plain booking.
@override final  String? planId;
@override final  String? planName;
/// Position in the plan (0 is the first Monday); null for a plain booking.
@override final  int? dayIndex;
/// True for a PLANNED workout dated before the client's today.
@override final  bool missed;
/// The client's rating, 1-5.
@override final  int? rating;

/// Create a copy of CalendarEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarEntryCopyWith<_CalendarEntry> get copyWith => __$CalendarEntryCopyWithImpl<_CalendarEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.workoutName, workoutName) || other.workoutName == workoutName)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientFirstName, clientFirstName) || other.clientFirstName == clientFirstName)&&(identical(other.clientLastName, clientLastName) || other.clientLastName == clientLastName)&&(identical(other.status, status) || other.status == status)&&(identical(other.relationshipStatus, relationshipStatus) || other.relationshipStatus == relationshipStatus)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,date,startTime,durationMinutes,workoutName,clientId,clientFirstName,clientLastName,status,relationshipStatus,planId,planName,dayIndex,missed,rating);
}

@override
String toString() {
    return 'CalendarEntry(id: $id, date: $date, startTime: $startTime, durationMinutes: $durationMinutes, workoutName: $workoutName, clientId: $clientId, clientFirstName: $clientFirstName, clientLastName: $clientLastName, status: $status, relationshipStatus: $relationshipStatus, planId: $planId, planName: $planName, dayIndex: $dayIndex, missed: $missed, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$CalendarEntryCopyWith<$Res> implements $CalendarEntryCopyWith<$Res> {
  factory _$CalendarEntryCopyWith(_CalendarEntry value, $Res Function(_CalendarEntry) _then) = __$CalendarEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime date, String? startTime, int? durationMinutes, String workoutName, String clientId, String clientFirstName, String clientLastName, WorkoutStatus status, CurrentRelationshipStatus relationshipStatus, String? planId, String? planName, int? dayIndex, bool missed, int? rating
});




}
/// @nodoc
class __$CalendarEntryCopyWithImpl<$Res>
    implements _$CalendarEntryCopyWith<$Res> {
  __$CalendarEntryCopyWithImpl(this._self, this._then);

  final _CalendarEntry _self;
  final $Res Function(_CalendarEntry) _then;

/// Create a copy of CalendarEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? date = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? workoutName = null,Object? clientId = null,Object? clientFirstName = null,Object? clientLastName = null,Object? status = null,Object? relationshipStatus = null,Object? planId = freezed,Object? planName = freezed,Object? dayIndex = freezed,Object? missed = null,Object? rating = freezed,}) {
  return _then(_CalendarEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,workoutName: null == workoutName ? _self.workoutName : workoutName // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientFirstName: null == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String,clientLastName: null == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,relationshipStatus: null == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,dayIndex: freezed == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int?,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
