// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_workout_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientWorkoutSummary {

 String get id; String get name; DateTime get scheduledDate;/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed.
 String? get startTime; int? get durationMinutes; WorkoutStatus get status;/// True for a PLANNED workout dated before the client's today.
 bool get missed;/// The client plan this workout belongs to; null for a plain booking.
 String? get planName; int get exerciseCount; int get setCount; int get doneSetCount; int? get perceivedExertion; int? get rating;
/// Create a copy of ClientWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<ClientWorkoutSummary> get copyWith => _$ClientWorkoutSummaryCopyWithImpl<ClientWorkoutSummary>(this as ClientWorkoutSummary, _$identity);

  /// Serializes this ClientWorkoutSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientWorkoutSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientWorkoutSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.scheduledDate, _this.scheduledDate) || other.scheduledDate == _this.scheduledDate)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.exerciseCount, _this.exerciseCount) || other.exerciseCount == _this.exerciseCount)&&(identical(other.setCount, _this.setCount) || other.setCount == _this.setCount)&&(identical(other.doneSetCount, _this.doneSetCount) || other.doneSetCount == _this.doneSetCount)&&(identical(other.perceivedExertion, _this.perceivedExertion) || other.perceivedExertion == _this.perceivedExertion)&&(identical(other.rating, _this.rating) || other.rating == _this.rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientWorkoutSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.scheduledDate,_this.startTime,_this.durationMinutes,_this.status,_this.missed,_this.planName,_this.exerciseCount,_this.setCount,_this.doneSetCount,_this.perceivedExertion,_this.rating);
}

@override
String toString() {
  final _this = this as ClientWorkoutSummary;
  return 'ClientWorkoutSummary(id: ${_this.id}, name: ${_this.name}, scheduledDate: ${_this.scheduledDate}, startTime: ${_this.startTime}, durationMinutes: ${_this.durationMinutes}, status: ${_this.status}, missed: ${_this.missed}, planName: ${_this.planName}, exerciseCount: ${_this.exerciseCount}, setCount: ${_this.setCount}, doneSetCount: ${_this.doneSetCount}, perceivedExertion: ${_this.perceivedExertion}, rating: ${_this.rating})';
}


}

/// @nodoc
abstract mixin class $ClientWorkoutSummaryCopyWith<$Res>  {
  factory $ClientWorkoutSummaryCopyWith(ClientWorkoutSummary value, $Res Function(ClientWorkoutSummary) _then) = _$ClientWorkoutSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime scheduledDate, String? startTime, int? durationMinutes, WorkoutStatus status, bool missed, String? planName, int exerciseCount, int setCount, int doneSetCount, int? perceivedExertion, int? rating
});




}
/// @nodoc
class _$ClientWorkoutSummaryCopyWithImpl<$Res>
    implements $ClientWorkoutSummaryCopyWith<$Res> {
  _$ClientWorkoutSummaryCopyWithImpl(this._self, this._then);

  final ClientWorkoutSummary _self;
  final $Res Function(ClientWorkoutSummary) _then;

/// Create a copy of ClientWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? scheduledDate = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? status = null,Object? missed = null,Object? planName = freezed,Object? exerciseCount = null,Object? setCount = null,Object? doneSetCount = null,Object? perceivedExertion = freezed,Object? rating = freezed,}) {
  return _then(ClientWorkoutSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,exerciseCount: null == exerciseCount ? _self.exerciseCount : exerciseCount // ignore: cast_nullable_to_non_nullable
as int,setCount: null == setCount ? _self.setCount : setCount // ignore: cast_nullable_to_non_nullable
as int,doneSetCount: null == doneSetCount ? _self.doneSetCount : doneSetCount // ignore: cast_nullable_to_non_nullable
as int,perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientWorkoutSummary].
extension ClientWorkoutSummaryPatterns on ClientWorkoutSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientWorkoutSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientWorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientWorkoutSummary value)  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientWorkoutSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  WorkoutStatus status,  bool missed,  String? planName,  int exerciseCount,  int setCount,  int doneSetCount,  int? perceivedExertion,  int? rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientWorkoutSummary() when $default != null:
return $default(_that.id,_that.name,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.status,_that.missed,_that.planName,_that.exerciseCount,_that.setCount,_that.doneSetCount,_that.perceivedExertion,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  WorkoutStatus status,  bool missed,  String? planName,  int exerciseCount,  int setCount,  int doneSetCount,  int? perceivedExertion,  int? rating)  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutSummary():
return $default(_that.id,_that.name,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.status,_that.missed,_that.planName,_that.exerciseCount,_that.setCount,_that.doneSetCount,_that.perceivedExertion,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime scheduledDate,  String? startTime,  int? durationMinutes,  WorkoutStatus status,  bool missed,  String? planName,  int exerciseCount,  int setCount,  int doneSetCount,  int? perceivedExertion,  int? rating)?  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutSummary() when $default != null:
return $default(_that.id,_that.name,_that.scheduledDate,_that.startTime,_that.durationMinutes,_that.status,_that.missed,_that.planName,_that.exerciseCount,_that.setCount,_that.doneSetCount,_that.perceivedExertion,_that.rating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientWorkoutSummary implements ClientWorkoutSummary {
  const _ClientWorkoutSummary({required this.id, required this.name, required this.scheduledDate, required this.startTime, required this.durationMinutes, required this.status, required this.missed, required this.planName, required this.exerciseCount, required this.setCount, required this.doneSetCount, required this.perceivedExertion, required this.rating});
  factory _ClientWorkoutSummary.fromJson(Map<String, dynamic> json) => _$ClientWorkoutSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  DateTime scheduledDate;
/// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed.
@override final  String? startTime;
@override final  int? durationMinutes;
@override final  WorkoutStatus status;
/// True for a PLANNED workout dated before the client's today.
@override final  bool missed;
/// The client plan this workout belongs to; null for a plain booking.
@override final  String? planName;
@override final  int exerciseCount;
@override final  int setCount;
@override final  int doneSetCount;
@override final  int? perceivedExertion;
@override final  int? rating;

/// Create a copy of ClientWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientWorkoutSummaryCopyWith<_ClientWorkoutSummary> get copyWith => __$ClientWorkoutSummaryCopyWithImpl<_ClientWorkoutSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientWorkoutSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientWorkoutSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes)&&(identical(other.status, status) || other.status == status)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.exerciseCount, exerciseCount) || other.exerciseCount == exerciseCount)&&(identical(other.setCount, setCount) || other.setCount == setCount)&&(identical(other.doneSetCount, doneSetCount) || other.doneSetCount == doneSetCount)&&(identical(other.perceivedExertion, perceivedExertion) || other.perceivedExertion == perceivedExertion)&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,scheduledDate,startTime,durationMinutes,status,missed,planName,exerciseCount,setCount,doneSetCount,perceivedExertion,rating);
}

@override
String toString() {
    return 'ClientWorkoutSummary(id: $id, name: $name, scheduledDate: $scheduledDate, startTime: $startTime, durationMinutes: $durationMinutes, status: $status, missed: $missed, planName: $planName, exerciseCount: $exerciseCount, setCount: $setCount, doneSetCount: $doneSetCount, perceivedExertion: $perceivedExertion, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$ClientWorkoutSummaryCopyWith<$Res> implements $ClientWorkoutSummaryCopyWith<$Res> {
  factory _$ClientWorkoutSummaryCopyWith(_ClientWorkoutSummary value, $Res Function(_ClientWorkoutSummary) _then) = __$ClientWorkoutSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime scheduledDate, String? startTime, int? durationMinutes, WorkoutStatus status, bool missed, String? planName, int exerciseCount, int setCount, int doneSetCount, int? perceivedExertion, int? rating
});




}
/// @nodoc
class __$ClientWorkoutSummaryCopyWithImpl<$Res>
    implements _$ClientWorkoutSummaryCopyWith<$Res> {
  __$ClientWorkoutSummaryCopyWithImpl(this._self, this._then);

  final _ClientWorkoutSummary _self;
  final $Res Function(_ClientWorkoutSummary) _then;

/// Create a copy of ClientWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? scheduledDate = null,Object? startTime = freezed,Object? durationMinutes = freezed,Object? status = null,Object? missed = null,Object? planName = freezed,Object? exerciseCount = null,Object? setCount = null,Object? doneSetCount = null,Object? perceivedExertion = freezed,Object? rating = freezed,}) {
  return _then(_ClientWorkoutSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,scheduledDate: null == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,exerciseCount: null == exerciseCount ? _self.exerciseCount : exerciseCount // ignore: cast_nullable_to_non_nullable
as int,setCount: null == setCount ? _self.setCount : setCount // ignore: cast_nullable_to_non_nullable
as int,doneSetCount: null == doneSetCount ? _self.doneSetCount : doneSetCount // ignore: cast_nullable_to_non_nullable
as int,perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
