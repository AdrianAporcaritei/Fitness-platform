// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan_workout_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlanWorkoutSummary {

 String get id; String get name;/// (week - 1) * 7 + weekday, where weekday 0 is Monday.
 int get dayIndex; int get exerciseCount;/// startDate + dayIndex on a client plan; null on a template.
 DateTime? get scheduledDate; WorkoutStatus get status;/// True for a PLANNED workout dated before the client's today.
 bool get missed;/// The client's rating, 1-5.
 int? get rating;
/// Create a copy of PlanWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanWorkoutSummaryCopyWith<PlanWorkoutSummary> get copyWith => _$PlanWorkoutSummaryCopyWithImpl<PlanWorkoutSummary>(this as PlanWorkoutSummary, _$identity);

  /// Serializes this PlanWorkoutSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanWorkoutSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanWorkoutSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.exerciseCount, _this.exerciseCount) || other.exerciseCount == _this.exerciseCount)&&(identical(other.scheduledDate, _this.scheduledDate) || other.scheduledDate == _this.scheduledDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.rating, _this.rating) || other.rating == _this.rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanWorkoutSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.dayIndex,_this.exerciseCount,_this.scheduledDate,_this.status,_this.missed,_this.rating);
}

@override
String toString() {
  final _this = this as PlanWorkoutSummary;
  return 'PlanWorkoutSummary(id: ${_this.id}, name: ${_this.name}, dayIndex: ${_this.dayIndex}, exerciseCount: ${_this.exerciseCount}, scheduledDate: ${_this.scheduledDate}, status: ${_this.status}, missed: ${_this.missed}, rating: ${_this.rating})';
}


}

/// @nodoc
abstract mixin class $PlanWorkoutSummaryCopyWith<$Res>  {
  factory $PlanWorkoutSummaryCopyWith(PlanWorkoutSummary value, $Res Function(PlanWorkoutSummary) _then) = _$PlanWorkoutSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, int dayIndex, int exerciseCount, DateTime? scheduledDate, WorkoutStatus status, bool missed, int? rating
});




}
/// @nodoc
class _$PlanWorkoutSummaryCopyWithImpl<$Res>
    implements $PlanWorkoutSummaryCopyWith<$Res> {
  _$PlanWorkoutSummaryCopyWithImpl(this._self, this._then);

  final PlanWorkoutSummary _self;
  final $Res Function(PlanWorkoutSummary) _then;

/// Create a copy of PlanWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? dayIndex = null,Object? exerciseCount = null,Object? scheduledDate = freezed,Object? status = null,Object? missed = null,Object? rating = freezed,}) {
  return _then(PlanWorkoutSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,exerciseCount: null == exerciseCount ? _self.exerciseCount : exerciseCount // ignore: cast_nullable_to_non_nullable
as int,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanWorkoutSummary].
extension PlanWorkoutSummaryPatterns on PlanWorkoutSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanWorkoutSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanWorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanWorkoutSummary value)  $default,){
final _that = this;
switch (_that) {
case _PlanWorkoutSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanWorkoutSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PlanWorkoutSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int dayIndex,  int exerciseCount,  DateTime? scheduledDate,  WorkoutStatus status,  bool missed,  int? rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanWorkoutSummary() when $default != null:
return $default(_that.id,_that.name,_that.dayIndex,_that.exerciseCount,_that.scheduledDate,_that.status,_that.missed,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int dayIndex,  int exerciseCount,  DateTime? scheduledDate,  WorkoutStatus status,  bool missed,  int? rating)  $default,) {final _that = this;
switch (_that) {
case _PlanWorkoutSummary():
return $default(_that.id,_that.name,_that.dayIndex,_that.exerciseCount,_that.scheduledDate,_that.status,_that.missed,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int dayIndex,  int exerciseCount,  DateTime? scheduledDate,  WorkoutStatus status,  bool missed,  int? rating)?  $default,) {final _that = this;
switch (_that) {
case _PlanWorkoutSummary() when $default != null:
return $default(_that.id,_that.name,_that.dayIndex,_that.exerciseCount,_that.scheduledDate,_that.status,_that.missed,_that.rating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanWorkoutSummary implements PlanWorkoutSummary {
  const _PlanWorkoutSummary({required this.id, required this.name, required this.dayIndex, required this.exerciseCount, required this.scheduledDate, required this.status, required this.missed, required this.rating});
  factory _PlanWorkoutSummary.fromJson(Map<String, dynamic> json) => _$PlanWorkoutSummaryFromJson(json);

@override final  String id;
@override final  String name;
/// (week - 1) * 7 + weekday, where weekday 0 is Monday.
@override final  int dayIndex;
@override final  int exerciseCount;
/// startDate + dayIndex on a client plan; null on a template.
@override final  DateTime? scheduledDate;
@override final  WorkoutStatus status;
/// True for a PLANNED workout dated before the client's today.
@override final  bool missed;
/// The client's rating, 1-5.
@override final  int? rating;

/// Create a copy of PlanWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanWorkoutSummaryCopyWith<_PlanWorkoutSummary> get copyWith => __$PlanWorkoutSummaryCopyWithImpl<_PlanWorkoutSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanWorkoutSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanWorkoutSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.exerciseCount, exerciseCount) || other.exerciseCount == exerciseCount)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,dayIndex,exerciseCount,scheduledDate,status,missed,rating);
}

@override
String toString() {
    return 'PlanWorkoutSummary(id: $id, name: $name, dayIndex: $dayIndex, exerciseCount: $exerciseCount, scheduledDate: $scheduledDate, status: $status, missed: $missed, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$PlanWorkoutSummaryCopyWith<$Res> implements $PlanWorkoutSummaryCopyWith<$Res> {
  factory _$PlanWorkoutSummaryCopyWith(_PlanWorkoutSummary value, $Res Function(_PlanWorkoutSummary) _then) = __$PlanWorkoutSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int dayIndex, int exerciseCount, DateTime? scheduledDate, WorkoutStatus status, bool missed, int? rating
});




}
/// @nodoc
class __$PlanWorkoutSummaryCopyWithImpl<$Res>
    implements _$PlanWorkoutSummaryCopyWith<$Res> {
  __$PlanWorkoutSummaryCopyWithImpl(this._self, this._then);

  final _PlanWorkoutSummary _self;
  final $Res Function(_PlanWorkoutSummary) _then;

/// Create a copy of PlanWorkoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? dayIndex = null,Object? exerciseCount = null,Object? scheduledDate = freezed,Object? status = null,Object? missed = null,Object? rating = freezed,}) {
  return _then(_PlanWorkoutSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,exerciseCount: null == exerciseCount ? _self.exerciseCount : exerciseCount // ignore: cast_nullable_to_non_nullable
as int,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutStatus,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as bool,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
