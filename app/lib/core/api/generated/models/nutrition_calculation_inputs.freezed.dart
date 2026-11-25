// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_calculation_inputs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionCalculationInputs {

 num get weightKg; DateTime get weightMeasuredOn; num get heightCm; int get ageYears; Sex get sex; ActivityLevel get activityLevel; int get adjustmentPct; num get proteinGPerKg; num get fatGPerKg;/// Null when the formula does not use body fat.
 num? get bodyFatPct; DateTime? get bodyFatMeasuredOn;
/// Create a copy of NutritionCalculationInputs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionCalculationInputsCopyWith<NutritionCalculationInputs> get copyWith => _$NutritionCalculationInputsCopyWithImpl<NutritionCalculationInputs>(this as NutritionCalculationInputs, _$identity);

  /// Serializes this NutritionCalculationInputs to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionCalculationInputs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionCalculationInputs&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.weightMeasuredOn, _this.weightMeasuredOn) || other.weightMeasuredOn == _this.weightMeasuredOn)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.ageYears, _this.ageYears) || other.ageYears == _this.ageYears)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.activityLevel, _this.activityLevel) || other.activityLevel == _this.activityLevel)&&(identical(other.adjustmentPct, _this.adjustmentPct) || other.adjustmentPct == _this.adjustmentPct)&&(identical(other.proteinGPerKg, _this.proteinGPerKg) || other.proteinGPerKg == _this.proteinGPerKg)&&(identical(other.fatGPerKg, _this.fatGPerKg) || other.fatGPerKg == _this.fatGPerKg)&&(identical(other.bodyFatPct, _this.bodyFatPct) || other.bodyFatPct == _this.bodyFatPct)&&(identical(other.bodyFatMeasuredOn, _this.bodyFatMeasuredOn) || other.bodyFatMeasuredOn == _this.bodyFatMeasuredOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionCalculationInputs;
  return Object.hash(runtimeType,_this.weightKg,_this.weightMeasuredOn,_this.heightCm,_this.ageYears,_this.sex,_this.activityLevel,_this.adjustmentPct,_this.proteinGPerKg,_this.fatGPerKg,_this.bodyFatPct,_this.bodyFatMeasuredOn);
}

@override
String toString() {
  final _this = this as NutritionCalculationInputs;
  return 'NutritionCalculationInputs(weightKg: ${_this.weightKg}, weightMeasuredOn: ${_this.weightMeasuredOn}, heightCm: ${_this.heightCm}, ageYears: ${_this.ageYears}, sex: ${_this.sex}, activityLevel: ${_this.activityLevel}, adjustmentPct: ${_this.adjustmentPct}, proteinGPerKg: ${_this.proteinGPerKg}, fatGPerKg: ${_this.fatGPerKg}, bodyFatPct: ${_this.bodyFatPct}, bodyFatMeasuredOn: ${_this.bodyFatMeasuredOn})';
}


}

/// @nodoc
abstract mixin class $NutritionCalculationInputsCopyWith<$Res>  {
  factory $NutritionCalculationInputsCopyWith(NutritionCalculationInputs value, $Res Function(NutritionCalculationInputs) _then) = _$NutritionCalculationInputsCopyWithImpl;
@useResult
$Res call({
 num weightKg, DateTime weightMeasuredOn, num heightCm, int ageYears, Sex sex, ActivityLevel activityLevel, int adjustmentPct, num proteinGPerKg, num fatGPerKg, num? bodyFatPct, DateTime? bodyFatMeasuredOn
});




}
/// @nodoc
class _$NutritionCalculationInputsCopyWithImpl<$Res>
    implements $NutritionCalculationInputsCopyWith<$Res> {
  _$NutritionCalculationInputsCopyWithImpl(this._self, this._then);

  final NutritionCalculationInputs _self;
  final $Res Function(NutritionCalculationInputs) _then;

/// Create a copy of NutritionCalculationInputs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weightKg = null,Object? weightMeasuredOn = null,Object? heightCm = null,Object? ageYears = null,Object? sex = null,Object? activityLevel = null,Object? adjustmentPct = null,Object? proteinGPerKg = null,Object? fatGPerKg = null,Object? bodyFatPct = freezed,Object? bodyFatMeasuredOn = freezed,}) {
  return _then(NutritionCalculationInputs(
weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num,weightMeasuredOn: null == weightMeasuredOn ? _self.weightMeasuredOn : weightMeasuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,ageYears: null == ageYears ? _self.ageYears : ageYears // ignore: cast_nullable_to_non_nullable
as int,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,adjustmentPct: null == adjustmentPct ? _self.adjustmentPct : adjustmentPct // ignore: cast_nullable_to_non_nullable
as int,proteinGPerKg: null == proteinGPerKg ? _self.proteinGPerKg : proteinGPerKg // ignore: cast_nullable_to_non_nullable
as num,fatGPerKg: null == fatGPerKg ? _self.fatGPerKg : fatGPerKg // ignore: cast_nullable_to_non_nullable
as num,bodyFatPct: freezed == bodyFatPct ? _self.bodyFatPct : bodyFatPct // ignore: cast_nullable_to_non_nullable
as num?,bodyFatMeasuredOn: freezed == bodyFatMeasuredOn ? _self.bodyFatMeasuredOn : bodyFatMeasuredOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [NutritionCalculationInputs].
extension NutritionCalculationInputsPatterns on NutritionCalculationInputs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionCalculationInputs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionCalculationInputs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionCalculationInputs value)  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculationInputs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionCalculationInputs value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculationInputs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num weightKg,  DateTime weightMeasuredOn,  num heightCm,  int ageYears,  Sex sex,  ActivityLevel activityLevel,  int adjustmentPct,  num proteinGPerKg,  num fatGPerKg,  num? bodyFatPct,  DateTime? bodyFatMeasuredOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionCalculationInputs() when $default != null:
return $default(_that.weightKg,_that.weightMeasuredOn,_that.heightCm,_that.ageYears,_that.sex,_that.activityLevel,_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg,_that.bodyFatPct,_that.bodyFatMeasuredOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num weightKg,  DateTime weightMeasuredOn,  num heightCm,  int ageYears,  Sex sex,  ActivityLevel activityLevel,  int adjustmentPct,  num proteinGPerKg,  num fatGPerKg,  num? bodyFatPct,  DateTime? bodyFatMeasuredOn)  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculationInputs():
return $default(_that.weightKg,_that.weightMeasuredOn,_that.heightCm,_that.ageYears,_that.sex,_that.activityLevel,_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg,_that.bodyFatPct,_that.bodyFatMeasuredOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num weightKg,  DateTime weightMeasuredOn,  num heightCm,  int ageYears,  Sex sex,  ActivityLevel activityLevel,  int adjustmentPct,  num proteinGPerKg,  num fatGPerKg,  num? bodyFatPct,  DateTime? bodyFatMeasuredOn)?  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculationInputs() when $default != null:
return $default(_that.weightKg,_that.weightMeasuredOn,_that.heightCm,_that.ageYears,_that.sex,_that.activityLevel,_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg,_that.bodyFatPct,_that.bodyFatMeasuredOn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionCalculationInputs implements NutritionCalculationInputs {
  const _NutritionCalculationInputs({required this.weightKg, required this.weightMeasuredOn, required this.heightCm, required this.ageYears, required this.sex, required this.activityLevel, required this.adjustmentPct, required this.proteinGPerKg, required this.fatGPerKg, this.bodyFatPct, this.bodyFatMeasuredOn});
  factory _NutritionCalculationInputs.fromJson(Map<String, dynamic> json) => _$NutritionCalculationInputsFromJson(json);

@override final  num weightKg;
@override final  DateTime weightMeasuredOn;
@override final  num heightCm;
@override final  int ageYears;
@override final  Sex sex;
@override final  ActivityLevel activityLevel;
@override final  int adjustmentPct;
@override final  num proteinGPerKg;
@override final  num fatGPerKg;
/// Null when the formula does not use body fat.
@override final  num? bodyFatPct;
@override final  DateTime? bodyFatMeasuredOn;

/// Create a copy of NutritionCalculationInputs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionCalculationInputsCopyWith<_NutritionCalculationInputs> get copyWith => __$NutritionCalculationInputsCopyWithImpl<_NutritionCalculationInputs>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionCalculationInputsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionCalculationInputs&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.weightMeasuredOn, weightMeasuredOn) || other.weightMeasuredOn == weightMeasuredOn)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.ageYears, ageYears) || other.ageYears == ageYears)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.adjustmentPct, adjustmentPct) || other.adjustmentPct == adjustmentPct)&&(identical(other.proteinGPerKg, proteinGPerKg) || other.proteinGPerKg == proteinGPerKg)&&(identical(other.fatGPerKg, fatGPerKg) || other.fatGPerKg == fatGPerKg)&&(identical(other.bodyFatPct, bodyFatPct) || other.bodyFatPct == bodyFatPct)&&(identical(other.bodyFatMeasuredOn, bodyFatMeasuredOn) || other.bodyFatMeasuredOn == bodyFatMeasuredOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,weightKg,weightMeasuredOn,heightCm,ageYears,sex,activityLevel,adjustmentPct,proteinGPerKg,fatGPerKg,bodyFatPct,bodyFatMeasuredOn);
}

@override
String toString() {
    return 'NutritionCalculationInputs(weightKg: $weightKg, weightMeasuredOn: $weightMeasuredOn, heightCm: $heightCm, ageYears: $ageYears, sex: $sex, activityLevel: $activityLevel, adjustmentPct: $adjustmentPct, proteinGPerKg: $proteinGPerKg, fatGPerKg: $fatGPerKg, bodyFatPct: $bodyFatPct, bodyFatMeasuredOn: $bodyFatMeasuredOn)';
}


}

/// @nodoc
abstract mixin class _$NutritionCalculationInputsCopyWith<$Res> implements $NutritionCalculationInputsCopyWith<$Res> {
  factory _$NutritionCalculationInputsCopyWith(_NutritionCalculationInputs value, $Res Function(_NutritionCalculationInputs) _then) = __$NutritionCalculationInputsCopyWithImpl;
@override @useResult
$Res call({
 num weightKg, DateTime weightMeasuredOn, num heightCm, int ageYears, Sex sex, ActivityLevel activityLevel, int adjustmentPct, num proteinGPerKg, num fatGPerKg, num? bodyFatPct, DateTime? bodyFatMeasuredOn
});




}
/// @nodoc
class __$NutritionCalculationInputsCopyWithImpl<$Res>
    implements _$NutritionCalculationInputsCopyWith<$Res> {
  __$NutritionCalculationInputsCopyWithImpl(this._self, this._then);

  final _NutritionCalculationInputs _self;
  final $Res Function(_NutritionCalculationInputs) _then;

/// Create a copy of NutritionCalculationInputs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weightKg = null,Object? weightMeasuredOn = null,Object? heightCm = null,Object? ageYears = null,Object? sex = null,Object? activityLevel = null,Object? adjustmentPct = null,Object? proteinGPerKg = null,Object? fatGPerKg = null,Object? bodyFatPct = freezed,Object? bodyFatMeasuredOn = freezed,}) {
  return _then(_NutritionCalculationInputs(
weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num,weightMeasuredOn: null == weightMeasuredOn ? _self.weightMeasuredOn : weightMeasuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,ageYears: null == ageYears ? _self.ageYears : ageYears // ignore: cast_nullable_to_non_nullable
as int,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,adjustmentPct: null == adjustmentPct ? _self.adjustmentPct : adjustmentPct // ignore: cast_nullable_to_non_nullable
as int,proteinGPerKg: null == proteinGPerKg ? _self.proteinGPerKg : proteinGPerKg // ignore: cast_nullable_to_non_nullable
as num,fatGPerKg: null == fatGPerKg ? _self.fatGPerKg : fatGPerKg // ignore: cast_nullable_to_non_nullable
as num,bodyFatPct: freezed == bodyFatPct ? _self.bodyFatPct : bodyFatPct // ignore: cast_nullable_to_non_nullable
as num?,bodyFatMeasuredOn: freezed == bodyFatMeasuredOn ? _self.bodyFatMeasuredOn : bodyFatMeasuredOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
