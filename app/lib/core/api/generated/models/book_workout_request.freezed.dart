// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookWorkoutRequest {

 String get clientId;/// A workout of the coach's library.
 String get workoutId; DateTime get date;/// Start time as HH:mm (24-hour, the client's wall-clock time). Optional, but only together with durationMinutes.
 String? get startTime;/// Duration in minutes (5 to 600). Optional, but only together with startTime; start plus duration must end by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
 int? get durationMinutes;
/// Create a copy of BookWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookWorkoutRequestCopyWith<BookWorkoutRequest> get copyWith => _$BookWorkoutRequestCopyWithImpl<BookWorkoutRequest>(this as BookWorkoutRequest, _$identity);

  /// Serializes this BookWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookWorkoutRequest&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.workoutId, _this.workoutId) || other.workoutId == _this.workoutId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.durationMinutes, _this.durationMinutes) || other.durationMinutes == _this.durationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookWorkoutRequest;
  return Object.hash(runtimeType,_this.clientId,_this.workoutId,_this.date,_this.startTime,_this.durationMinutes);
}

@override
String toString() {
  final _this = this as BookWorkoutRequest;
  return 'BookWorkoutRequest(clientId: ${_this.clientId}, workoutId: ${_this.workoutId}, date: ${_this.date}, startTime: ${_this.startTime}, durationMinutes: ${_this.durationMinutes})';
}


}

/// @nodoc
abstract mixin class $BookWorkoutRequestCopyWith<$Res>  {
  factory $BookWorkoutRequestCopyWith(BookWorkoutRequest value, $Res Function(BookWorkoutRequest) _then) = _$BookWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 String clientId, String workoutId, DateTime date, String? startTime, int? durationMinutes
});




}
/// @nodoc
class _$BookWorkoutRequestCopyWithImpl<$Res>
    implements $BookWorkoutRequestCopyWith<$Res> {
  _$BookWorkoutRequestCopyWithImpl(this._self, this._then);

  final BookWorkoutRequest _self;
  final $Res Function(BookWorkoutRequest) _then;

/// Create a copy of BookWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? workoutId = null,Object? date = null,Object? startTime = freezed,Object? durationMinutes = freezed,}) {
  return _then(BookWorkoutRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,workoutId: null == workoutId ? _self.workoutId : workoutId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookWorkoutRequest].
extension BookWorkoutRequestPatterns on BookWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _BookWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _BookWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientId,  String workoutId,  DateTime date,  String? startTime,  int? durationMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookWorkoutRequest() when $default != null:
return $default(_that.clientId,_that.workoutId,_that.date,_that.startTime,_that.durationMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientId,  String workoutId,  DateTime date,  String? startTime,  int? durationMinutes)  $default,) {final _that = this;
switch (_that) {
case _BookWorkoutRequest():
return $default(_that.clientId,_that.workoutId,_that.date,_that.startTime,_that.durationMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientId,  String workoutId,  DateTime date,  String? startTime,  int? durationMinutes)?  $default,) {final _that = this;
switch (_that) {
case _BookWorkoutRequest() when $default != null:
return $default(_that.clientId,_that.workoutId,_that.date,_that.startTime,_that.durationMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookWorkoutRequest implements BookWorkoutRequest {
  const _BookWorkoutRequest({required this.clientId, required this.workoutId, required this.date, this.startTime, this.durationMinutes});
  factory _BookWorkoutRequest.fromJson(Map<String, dynamic> json) => _$BookWorkoutRequestFromJson(json);

@override final  String clientId;
/// A workout of the coach's library.
@override final  String workoutId;
@override final  DateTime date;
/// Start time as HH:mm (24-hour, the client's wall-clock time). Optional, but only together with durationMinutes.
@override final  String? startTime;
/// Duration in minutes (5 to 600). Optional, but only together with startTime; start plus duration must end by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
@override final  int? durationMinutes;

/// Create a copy of BookWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookWorkoutRequestCopyWith<_BookWorkoutRequest> get copyWith => __$BookWorkoutRequestCopyWithImpl<_BookWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookWorkoutRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.workoutId, workoutId) || other.workoutId == workoutId)&&(identical(other.date, date) || other.date == date)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.durationMinutes, durationMinutes) || other.durationMinutes == durationMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientId,workoutId,date,startTime,durationMinutes);
}

@override
String toString() {
    return 'BookWorkoutRequest(clientId: $clientId, workoutId: $workoutId, date: $date, startTime: $startTime, durationMinutes: $durationMinutes)';
}


}

/// @nodoc
abstract mixin class _$BookWorkoutRequestCopyWith<$Res> implements $BookWorkoutRequestCopyWith<$Res> {
  factory _$BookWorkoutRequestCopyWith(_BookWorkoutRequest value, $Res Function(_BookWorkoutRequest) _then) = __$BookWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientId, String workoutId, DateTime date, String? startTime, int? durationMinutes
});




}
/// @nodoc
class __$BookWorkoutRequestCopyWithImpl<$Res>
    implements _$BookWorkoutRequestCopyWith<$Res> {
  __$BookWorkoutRequestCopyWithImpl(this._self, this._then);

  final _BookWorkoutRequest _self;
  final $Res Function(_BookWorkoutRequest) _then;

/// Create a copy of BookWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? workoutId = null,Object? date = null,Object? startTime = freezed,Object? durationMinutes = freezed,}) {
  return _then(_BookWorkoutRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,workoutId: null == workoutId ? _self.workoutId : workoutId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String?,durationMinutes: freezed == durationMinutes ? _self.durationMinutes : durationMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
