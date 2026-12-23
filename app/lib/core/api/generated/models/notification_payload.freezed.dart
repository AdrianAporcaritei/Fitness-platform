// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPayload {

 NotificationAssignmentKind? get kind; String? get workoutId; String? get workoutName; int? get stars; String? get planId; String? get planName; DateTime? get startDate; DateTime? get date; DateTime? get weekStart; String? get reviewId; String? get taskId; String? get title; DateTime? get dueDate;
/// Create a copy of NotificationPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPayloadCopyWith<NotificationPayload> get copyWith => _$NotificationPayloadCopyWithImpl<NotificationPayload>(this as NotificationPayload, _$identity);

  /// Serializes this NotificationPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPayload;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPayload&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.workoutId, _this.workoutId) || other.workoutId == _this.workoutId)&&(identical(other.workoutName, _this.workoutName) || other.workoutName == _this.workoutName)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.weekStart, _this.weekStart) || other.weekStart == _this.weekStart)&&(identical(other.reviewId, _this.reviewId) || other.reviewId == _this.reviewId)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPayload;
  return Object.hash(runtimeType,_this.kind,_this.workoutId,_this.workoutName,_this.stars,_this.planId,_this.planName,_this.startDate,_this.date,_this.weekStart,_this.reviewId,_this.taskId,_this.title,_this.dueDate);
}

@override
String toString() {
  final _this = this as NotificationPayload;
  return 'NotificationPayload(kind: ${_this.kind}, workoutId: ${_this.workoutId}, workoutName: ${_this.workoutName}, stars: ${_this.stars}, planId: ${_this.planId}, planName: ${_this.planName}, startDate: ${_this.startDate}, date: ${_this.date}, weekStart: ${_this.weekStart}, reviewId: ${_this.reviewId}, taskId: ${_this.taskId}, title: ${_this.title}, dueDate: ${_this.dueDate})';
}


}

/// @nodoc
abstract mixin class $NotificationPayloadCopyWith<$Res>  {
  factory $NotificationPayloadCopyWith(NotificationPayload value, $Res Function(NotificationPayload) _then) = _$NotificationPayloadCopyWithImpl;
@useResult
$Res call({
 NotificationAssignmentKind? kind, String? workoutId, String? workoutName, int? stars, String? planId, String? planName, DateTime? startDate, DateTime? date, DateTime? weekStart, String? reviewId, String? taskId, String? title, DateTime? dueDate
});




}
/// @nodoc
class _$NotificationPayloadCopyWithImpl<$Res>
    implements $NotificationPayloadCopyWith<$Res> {
  _$NotificationPayloadCopyWithImpl(this._self, this._then);

  final NotificationPayload _self;
  final $Res Function(NotificationPayload) _then;

/// Create a copy of NotificationPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? workoutId = freezed,Object? workoutName = freezed,Object? stars = freezed,Object? planId = freezed,Object? planName = freezed,Object? startDate = freezed,Object? date = freezed,Object? weekStart = freezed,Object? reviewId = freezed,Object? taskId = freezed,Object? title = freezed,Object? dueDate = freezed,}) {
  return _then(NotificationPayload(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationAssignmentKind?,workoutId: freezed == workoutId ? _self.workoutId : workoutId // ignore: cast_nullable_to_non_nullable
as String?,workoutName: freezed == workoutName ? _self.workoutName : workoutName // ignore: cast_nullable_to_non_nullable
as String?,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekStart: freezed == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewId: freezed == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPayload].
extension NotificationPayloadPatterns on NotificationPayload {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPayload() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPayload value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPayload():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPayload value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPayload() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotificationAssignmentKind? kind,  String? workoutId,  String? workoutName,  int? stars,  String? planId,  String? planName,  DateTime? startDate,  DateTime? date,  DateTime? weekStart,  String? reviewId,  String? taskId,  String? title,  DateTime? dueDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPayload() when $default != null:
return $default(_that.kind,_that.workoutId,_that.workoutName,_that.stars,_that.planId,_that.planName,_that.startDate,_that.date,_that.weekStart,_that.reviewId,_that.taskId,_that.title,_that.dueDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotificationAssignmentKind? kind,  String? workoutId,  String? workoutName,  int? stars,  String? planId,  String? planName,  DateTime? startDate,  DateTime? date,  DateTime? weekStart,  String? reviewId,  String? taskId,  String? title,  DateTime? dueDate)  $default,) {final _that = this;
switch (_that) {
case _NotificationPayload():
return $default(_that.kind,_that.workoutId,_that.workoutName,_that.stars,_that.planId,_that.planName,_that.startDate,_that.date,_that.weekStart,_that.reviewId,_that.taskId,_that.title,_that.dueDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotificationAssignmentKind? kind,  String? workoutId,  String? workoutName,  int? stars,  String? planId,  String? planName,  DateTime? startDate,  DateTime? date,  DateTime? weekStart,  String? reviewId,  String? taskId,  String? title,  DateTime? dueDate)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPayload() when $default != null:
return $default(_that.kind,_that.workoutId,_that.workoutName,_that.stars,_that.planId,_that.planName,_that.startDate,_that.date,_that.weekStart,_that.reviewId,_that.taskId,_that.title,_that.dueDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationPayload implements NotificationPayload {
  const _NotificationPayload({this.kind, this.workoutId, this.workoutName, this.stars, this.planId, this.planName, this.startDate, this.date, this.weekStart, this.reviewId, this.taskId, this.title, this.dueDate});
  factory _NotificationPayload.fromJson(Map<String, dynamic> json) => _$NotificationPayloadFromJson(json);

@override final  NotificationAssignmentKind? kind;
@override final  String? workoutId;
@override final  String? workoutName;
@override final  int? stars;
@override final  String? planId;
@override final  String? planName;
@override final  DateTime? startDate;
@override final  DateTime? date;
@override final  DateTime? weekStart;
@override final  String? reviewId;
@override final  String? taskId;
@override final  String? title;
@override final  DateTime? dueDate;

/// Create a copy of NotificationPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPayloadCopyWith<_NotificationPayload> get copyWith => __$NotificationPayloadCopyWithImpl<_NotificationPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPayload&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.workoutId, workoutId) || other.workoutId == workoutId)&&(identical(other.workoutName, workoutName) || other.workoutName == workoutName)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.date, date) || other.date == date)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.reviewId, reviewId) || other.reviewId == reviewId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.title, title) || other.title == title)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,workoutId,workoutName,stars,planId,planName,startDate,date,weekStart,reviewId,taskId,title,dueDate);
}

@override
String toString() {
    return 'NotificationPayload(kind: $kind, workoutId: $workoutId, workoutName: $workoutName, stars: $stars, planId: $planId, planName: $planName, startDate: $startDate, date: $date, weekStart: $weekStart, reviewId: $reviewId, taskId: $taskId, title: $title, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class _$NotificationPayloadCopyWith<$Res> implements $NotificationPayloadCopyWith<$Res> {
  factory _$NotificationPayloadCopyWith(_NotificationPayload value, $Res Function(_NotificationPayload) _then) = __$NotificationPayloadCopyWithImpl;
@override @useResult
$Res call({
 NotificationAssignmentKind? kind, String? workoutId, String? workoutName, int? stars, String? planId, String? planName, DateTime? startDate, DateTime? date, DateTime? weekStart, String? reviewId, String? taskId, String? title, DateTime? dueDate
});




}
/// @nodoc
class __$NotificationPayloadCopyWithImpl<$Res>
    implements _$NotificationPayloadCopyWith<$Res> {
  __$NotificationPayloadCopyWithImpl(this._self, this._then);

  final _NotificationPayload _self;
  final $Res Function(_NotificationPayload) _then;

/// Create a copy of NotificationPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? workoutId = freezed,Object? workoutName = freezed,Object? stars = freezed,Object? planId = freezed,Object? planName = freezed,Object? startDate = freezed,Object? date = freezed,Object? weekStart = freezed,Object? reviewId = freezed,Object? taskId = freezed,Object? title = freezed,Object? dueDate = freezed,}) {
  return _then(_NotificationPayload(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationAssignmentKind?,workoutId: freezed == workoutId ? _self.workoutId : workoutId // ignore: cast_nullable_to_non_nullable
as String?,workoutName: freezed == workoutName ? _self.workoutName : workoutName // ignore: cast_nullable_to_non_nullable
as String?,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,weekStart: freezed == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewId: freezed == reviewId ? _self.reviewId : reviewId // ignore: cast_nullable_to_non_nullable
as String?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
