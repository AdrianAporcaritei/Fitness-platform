// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_range.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryRange {

 DateTime get from; DateTime get to;/// Only dates with a diary row or a ticked meal, ascending.
 List<DiaryDaySummary> get days;
/// Create a copy of DiaryRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryRangeCopyWith<DiaryRange> get copyWith => _$DiaryRangeCopyWithImpl<DiaryRange>(this as DiaryRange, _$identity);

  /// Serializes this DiaryRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryRange&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&const DeepCollectionEquality().equals(other.days, _this.days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryRange;
  return Object.hash(runtimeType,_this.from,_this.to,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as DiaryRange;
  return 'DiaryRange(from: ${_this.from}, to: ${_this.to}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $DiaryRangeCopyWith<$Res>  {
  factory $DiaryRangeCopyWith(DiaryRange value, $Res Function(DiaryRange) _then) = _$DiaryRangeCopyWithImpl;
@useResult
$Res call({
 DateTime from, DateTime to, List<DiaryDaySummary> days
});




}
/// @nodoc
class _$DiaryRangeCopyWithImpl<$Res>
    implements $DiaryRangeCopyWith<$Res> {
  _$DiaryRangeCopyWithImpl(this._self, this._then);

  final DiaryRange _self;
  final $Res Function(DiaryRange) _then;

/// Create a copy of DiaryRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? days = null,}) {
  return _then(DiaryRange(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<DiaryDaySummary>,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryRange].
extension DiaryRangePatterns on DiaryRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryRange value)  $default,){
final _that = this;
switch (_that) {
case _DiaryRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryRange value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime from,  DateTime to,  List<DiaryDaySummary> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryRange() when $default != null:
return $default(_that.from,_that.to,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime from,  DateTime to,  List<DiaryDaySummary> days)  $default,) {final _that = this;
switch (_that) {
case _DiaryRange():
return $default(_that.from,_that.to,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime from,  DateTime to,  List<DiaryDaySummary> days)?  $default,) {final _that = this;
switch (_that) {
case _DiaryRange() when $default != null:
return $default(_that.from,_that.to,_that.days);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryRange implements DiaryRange {
  const _DiaryRange({required this.from, required this.to, required  List<DiaryDaySummary> days}): _days = days;
  factory _DiaryRange.fromJson(Map<String, dynamic> json) => _$DiaryRangeFromJson(json);

@override final  DateTime from;
@override final  DateTime to;
/// Only dates with a diary row or a ticked meal, ascending.
 final  List<DiaryDaySummary> _days;
/// Only dates with a diary row or a ticked meal, ascending.
@override List<DiaryDaySummary> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of DiaryRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryRangeCopyWith<_DiaryRange> get copyWith => __$DiaryRangeCopyWithImpl<_DiaryRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryRange&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other.days, _days));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'DiaryRange(from: $from, to: $to, days: $days)';
}


}

/// @nodoc
abstract mixin class _$DiaryRangeCopyWith<$Res> implements $DiaryRangeCopyWith<$Res> {
  factory _$DiaryRangeCopyWith(_DiaryRange value, $Res Function(_DiaryRange) _then) = __$DiaryRangeCopyWithImpl;
@override @useResult
$Res call({
 DateTime from, DateTime to, List<DiaryDaySummary> days
});




}
/// @nodoc
class __$DiaryRangeCopyWithImpl<$Res>
    implements _$DiaryRangeCopyWith<$Res> {
  __$DiaryRangeCopyWithImpl(this._self, this._then);

  final _DiaryRange _self;
  final $Res Function(_DiaryRange) _then;

/// Create a copy of DiaryRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? days = null,}) {
  return _then(_DiaryRange(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<DiaryDaySummary>,
  ));
}


}

// dart format on
