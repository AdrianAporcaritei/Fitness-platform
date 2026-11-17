// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_day_range.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealDayRange {

/// The client's today.
 DateTime get today; DateTime get from; DateTime get to;/// Only dates with a visible plan day, ascending.
 List<MealDaySummary> get days;
/// Create a copy of MealDayRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealDayRangeCopyWith<MealDayRange> get copyWith => _$MealDayRangeCopyWithImpl<MealDayRange>(this as MealDayRange, _$identity);

  /// Serializes this MealDayRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealDayRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealDayRange&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealDayRange;
  return Object.hash(runtimeType,_this.today,_this.from,_this.to,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as MealDayRange;
  return 'MealDayRange(today: ${_this.today}, from: ${_this.from}, to: ${_this.to}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $MealDayRangeCopyWith<$Res>  {
  factory $MealDayRangeCopyWith(MealDayRange value, $Res Function(MealDayRange) _then) = _$MealDayRangeCopyWithImpl;
@useResult
$Res call({
 DateTime today, DateTime from, DateTime to, List<MealDaySummary> days
});




}
/// @nodoc
class _$MealDayRangeCopyWithImpl<$Res>
    implements $MealDayRangeCopyWith<$Res> {
  _$MealDayRangeCopyWithImpl(this._self, this._then);

  final MealDayRange _self;
  final $Res Function(MealDayRange) _then;

/// Create a copy of MealDayRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? from = null,Object? to = null,Object? days = null,}) {
  return _then(MealDayRange(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<MealDaySummary>,
  ));
}

}


/// Adds pattern-matching-related methods to [MealDayRange].
extension MealDayRangePatterns on MealDayRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealDayRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealDayRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealDayRange value)  $default,){
final _that = this;
switch (_that) {
case _MealDayRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealDayRange value)?  $default,){
final _that = this;
switch (_that) {
case _MealDayRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime today,  DateTime from,  DateTime to,  List<MealDaySummary> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealDayRange() when $default != null:
return $default(_that.today,_that.from,_that.to,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime today,  DateTime from,  DateTime to,  List<MealDaySummary> days)  $default,) {final _that = this;
switch (_that) {
case _MealDayRange():
return $default(_that.today,_that.from,_that.to,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime today,  DateTime from,  DateTime to,  List<MealDaySummary> days)?  $default,) {final _that = this;
switch (_that) {
case _MealDayRange() when $default != null:
return $default(_that.today,_that.from,_that.to,_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealDayRange implements MealDayRange {
  const _MealDayRange({required this.today, required this.from, required this.to, required  List<MealDaySummary> days}): _days = days;
  factory _MealDayRange.fromJson(Map<String, dynamic> json) => _$MealDayRangeFromJson(json);

/// The client's today.
@override final  DateTime today;
@override final  DateTime from;
@override final  DateTime to;
/// Only dates with a visible plan day, ascending.
 final  List<MealDaySummary> _days;
/// Only dates with a visible plan day, ascending.
@override List<MealDaySummary> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of MealDayRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealDayRangeCopyWith<_MealDayRange> get copyWith => __$MealDayRangeCopyWithImpl<_MealDayRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealDayRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealDayRange&&(identical(other.today, today) || other.today == today)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,today,from,to,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'MealDayRange(today: $today, from: $from, to: $to, days: $days)';
}


}

/// @nodoc
abstract mixin class _$MealDayRangeCopyWith<$Res> implements $MealDayRangeCopyWith<$Res> {
  factory _$MealDayRangeCopyWith(_MealDayRange value, $Res Function(_MealDayRange) _then) = __$MealDayRangeCopyWithImpl;
@override @useResult
$Res call({
 DateTime today, DateTime from, DateTime to, List<MealDaySummary> days
});




}
/// @nodoc
class __$MealDayRangeCopyWithImpl<$Res>
    implements _$MealDayRangeCopyWith<$Res> {
  __$MealDayRangeCopyWithImpl(this._self, this._then);

  final _MealDayRange _self;
  final $Res Function(_MealDayRange) _then;

/// Create a copy of MealDayRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? from = null,Object? to = null,Object? days = null,}) {
  return _then(_MealDayRange(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<MealDaySummary>,
  ));
}


}

// dart format on
