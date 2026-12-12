// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_week_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewWeekDay {

 DateTime get date;/// Null for days after the client's today; 0 for past days with nothing eaten.
 num? get eatenKcal;/// The target in force on that day; null when none.
 int? get targetKcal; bool get workoutCompleted;
/// Create a copy of OverviewWeekDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewWeekDayCopyWith<OverviewWeekDay> get copyWith => _$OverviewWeekDayCopyWithImpl<OverviewWeekDay>(this as OverviewWeekDay, _$identity);

  /// Serializes this OverviewWeekDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewWeekDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewWeekDay&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.eatenKcal, _this.eatenKcal) || other.eatenKcal == _this.eatenKcal)&&(identical(other.targetKcal, _this.targetKcal) || other.targetKcal == _this.targetKcal)&&(identical(other.workoutCompleted, _this.workoutCompleted) || other.workoutCompleted == _this.workoutCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewWeekDay;
  return Object.hash(runtimeType,_this.date,_this.eatenKcal,_this.targetKcal,_this.workoutCompleted);
}

@override
String toString() {
  final _this = this as OverviewWeekDay;
  return 'OverviewWeekDay(date: ${_this.date}, eatenKcal: ${_this.eatenKcal}, targetKcal: ${_this.targetKcal}, workoutCompleted: ${_this.workoutCompleted})';
}


}

/// @nodoc
abstract mixin class $OverviewWeekDayCopyWith<$Res>  {
  factory $OverviewWeekDayCopyWith(OverviewWeekDay value, $Res Function(OverviewWeekDay) _then) = _$OverviewWeekDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, num? eatenKcal, int? targetKcal, bool workoutCompleted
});




}
/// @nodoc
class _$OverviewWeekDayCopyWithImpl<$Res>
    implements $OverviewWeekDayCopyWith<$Res> {
  _$OverviewWeekDayCopyWithImpl(this._self, this._then);

  final OverviewWeekDay _self;
  final $Res Function(OverviewWeekDay) _then;

/// Create a copy of OverviewWeekDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? eatenKcal = freezed,Object? targetKcal = freezed,Object? workoutCompleted = null,}) {
  return _then(OverviewWeekDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,eatenKcal: freezed == eatenKcal ? _self.eatenKcal : eatenKcal // ignore: cast_nullable_to_non_nullable
as num?,targetKcal: freezed == targetKcal ? _self.targetKcal : targetKcal // ignore: cast_nullable_to_non_nullable
as int?,workoutCompleted: null == workoutCompleted ? _self.workoutCompleted : workoutCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OverviewWeekDay].
extension OverviewWeekDayPatterns on OverviewWeekDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewWeekDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewWeekDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewWeekDay value)  $default,){
final _that = this;
switch (_that) {
case _OverviewWeekDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewWeekDay value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewWeekDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  num? eatenKcal,  int? targetKcal,  bool workoutCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewWeekDay() when $default != null:
return $default(_that.date,_that.eatenKcal,_that.targetKcal,_that.workoutCompleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  num? eatenKcal,  int? targetKcal,  bool workoutCompleted)  $default,) {final _that = this;
switch (_that) {
case _OverviewWeekDay():
return $default(_that.date,_that.eatenKcal,_that.targetKcal,_that.workoutCompleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  num? eatenKcal,  int? targetKcal,  bool workoutCompleted)?  $default,) {final _that = this;
switch (_that) {
case _OverviewWeekDay() when $default != null:
return $default(_that.date,_that.eatenKcal,_that.targetKcal,_that.workoutCompleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewWeekDay implements OverviewWeekDay {
  const _OverviewWeekDay({required this.date, required this.eatenKcal, required this.targetKcal, required this.workoutCompleted});
  factory _OverviewWeekDay.fromJson(Map<String, dynamic> json) => _$OverviewWeekDayFromJson(json);

@override final  DateTime date;
/// Null for days after the client's today; 0 for past days with nothing eaten.
@override final  num? eatenKcal;
/// The target in force on that day; null when none.
@override final  int? targetKcal;
@override final  bool workoutCompleted;

/// Create a copy of OverviewWeekDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewWeekDayCopyWith<_OverviewWeekDay> get copyWith => __$OverviewWeekDayCopyWithImpl<_OverviewWeekDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewWeekDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewWeekDay&&(identical(other.date, date) || other.date == date)&&(identical(other.eatenKcal, eatenKcal) || other.eatenKcal == eatenKcal)&&(identical(other.targetKcal, targetKcal) || other.targetKcal == targetKcal)&&(identical(other.workoutCompleted, workoutCompleted) || other.workoutCompleted == workoutCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,eatenKcal,targetKcal,workoutCompleted);
}

@override
String toString() {
    return 'OverviewWeekDay(date: $date, eatenKcal: $eatenKcal, targetKcal: $targetKcal, workoutCompleted: $workoutCompleted)';
}


}

/// @nodoc
abstract mixin class _$OverviewWeekDayCopyWith<$Res> implements $OverviewWeekDayCopyWith<$Res> {
  factory _$OverviewWeekDayCopyWith(_OverviewWeekDay value, $Res Function(_OverviewWeekDay) _then) = __$OverviewWeekDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, num? eatenKcal, int? targetKcal, bool workoutCompleted
});




}
/// @nodoc
class __$OverviewWeekDayCopyWithImpl<$Res>
    implements _$OverviewWeekDayCopyWith<$Res> {
  __$OverviewWeekDayCopyWithImpl(this._self, this._then);

  final _OverviewWeekDay _self;
  final $Res Function(_OverviewWeekDay) _then;

/// Create a copy of OverviewWeekDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? eatenKcal = freezed,Object? targetKcal = freezed,Object? workoutCompleted = null,}) {
  return _then(_OverviewWeekDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,eatenKcal: freezed == eatenKcal ? _self.eatenKcal : eatenKcal // ignore: cast_nullable_to_non_nullable
as num?,targetKcal: freezed == targetKcal ? _self.targetKcal : targetKcal // ignore: cast_nullable_to_non_nullable
as int?,workoutCompleted: null == workoutCompleted ? _self.workoutCompleted : workoutCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
