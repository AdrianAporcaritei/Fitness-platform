// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_day_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealDaySummary {

 DateTime get date; String get planId; Nutrients get totals;
/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealDaySummaryCopyWith<MealDaySummary> get copyWith => _$MealDaySummaryCopyWithImpl<MealDaySummary>(this as MealDaySummary, _$identity);

  /// Serializes this MealDaySummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealDaySummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealDaySummary&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.totals, _this.totals) || other.totals == _this.totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealDaySummary;
  return Object.hash(runtimeType,_this.date,_this.planId,_this.totals);
}

@override
String toString() {
  final _this = this as MealDaySummary;
  return 'MealDaySummary(date: ${_this.date}, planId: ${_this.planId}, totals: ${_this.totals})';
}


}

/// @nodoc
abstract mixin class $MealDaySummaryCopyWith<$Res>  {
  factory $MealDaySummaryCopyWith(MealDaySummary value, $Res Function(MealDaySummary) _then) = _$MealDaySummaryCopyWithImpl;
@useResult
$Res call({
 DateTime date, String planId, Nutrients totals
});


$NutrientsCopyWith<$Res> get totals;

}
/// @nodoc
class _$MealDaySummaryCopyWithImpl<$Res>
    implements $MealDaySummaryCopyWith<$Res> {
  _$MealDaySummaryCopyWithImpl(this._self, this._then);

  final MealDaySummary _self;
  final $Res Function(MealDaySummary) _then;

/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? planId = null,Object? totals = null,}) {
  return _then(MealDaySummary(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Nutrients,
  ));
}
/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get totals {
  
  return $NutrientsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [MealDaySummary].
extension MealDaySummaryPatterns on MealDaySummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealDaySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealDaySummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealDaySummary value)  $default,){
final _that = this;
switch (_that) {
case _MealDaySummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealDaySummary value)?  $default,){
final _that = this;
switch (_that) {
case _MealDaySummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  String planId,  Nutrients totals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealDaySummary() when $default != null:
return $default(_that.date,_that.planId,_that.totals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  String planId,  Nutrients totals)  $default,) {final _that = this;
switch (_that) {
case _MealDaySummary():
return $default(_that.date,_that.planId,_that.totals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  String planId,  Nutrients totals)?  $default,) {final _that = this;
switch (_that) {
case _MealDaySummary() when $default != null:
return $default(_that.date,_that.planId,_that.totals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealDaySummary implements MealDaySummary {
  const _MealDaySummary({required this.date, required this.planId, required this.totals});
  factory _MealDaySummary.fromJson(Map<String, dynamic> json) => _$MealDaySummaryFromJson(json);

@override final  DateTime date;
@override final  String planId;
@override final  Nutrients totals;

/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealDaySummaryCopyWith<_MealDaySummary> get copyWith => __$MealDaySummaryCopyWithImpl<_MealDaySummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealDaySummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealDaySummary&&(identical(other.date, date) || other.date == date)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.totals, totals) || other.totals == totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,planId,totals);
}

@override
String toString() {
    return 'MealDaySummary(date: $date, planId: $planId, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$MealDaySummaryCopyWith<$Res> implements $MealDaySummaryCopyWith<$Res> {
  factory _$MealDaySummaryCopyWith(_MealDaySummary value, $Res Function(_MealDaySummary) _then) = __$MealDaySummaryCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, String planId, Nutrients totals
});


@override $NutrientsCopyWith<$Res> get totals;

}
/// @nodoc
class __$MealDaySummaryCopyWithImpl<$Res>
    implements _$MealDaySummaryCopyWith<$Res> {
  __$MealDaySummaryCopyWithImpl(this._self, this._then);

  final _MealDaySummary _self;
  final $Res Function(_MealDaySummary) _then;

/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? planId = null,Object? totals = null,}) {
  return _then(_MealDaySummary(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Nutrients,
  ));
}

/// Create a copy of MealDaySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get totals {
  
  return $NutrientsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}

// dart format on
