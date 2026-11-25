// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_calculation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionCalculation {

 BmrFormula get formula; NutritionCalculationInputs get inputs;/// kcal/day, one decimal.
 num get bmr;/// kcal/day, one decimal.
 num get tdee; int get adjustmentKcal; int get kcal; num get proteinG; num get carbsG; num get fatG;
/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionCalculationCopyWith<NutritionCalculation> get copyWith => _$NutritionCalculationCopyWithImpl<NutritionCalculation>(this as NutritionCalculation, _$identity);

  /// Serializes this NutritionCalculation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionCalculation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionCalculation&&(identical(other.formula, _this.formula) || other.formula == _this.formula)&&(identical(other.inputs, _this.inputs) || other.inputs == _this.inputs)&&(identical(other.bmr, _this.bmr) || other.bmr == _this.bmr)&&(identical(other.tdee, _this.tdee) || other.tdee == _this.tdee)&&(identical(other.adjustmentKcal, _this.adjustmentKcal) || other.adjustmentKcal == _this.adjustmentKcal)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionCalculation;
  return Object.hash(runtimeType,_this.formula,_this.inputs,_this.bmr,_this.tdee,_this.adjustmentKcal,_this.kcal,_this.proteinG,_this.carbsG,_this.fatG);
}

@override
String toString() {
  final _this = this as NutritionCalculation;
  return 'NutritionCalculation(formula: ${_this.formula}, inputs: ${_this.inputs}, bmr: ${_this.bmr}, tdee: ${_this.tdee}, adjustmentKcal: ${_this.adjustmentKcal}, kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG})';
}


}

/// @nodoc
abstract mixin class $NutritionCalculationCopyWith<$Res>  {
  factory $NutritionCalculationCopyWith(NutritionCalculation value, $Res Function(NutritionCalculation) _then) = _$NutritionCalculationCopyWithImpl;
@useResult
$Res call({
 BmrFormula formula, NutritionCalculationInputs inputs, num bmr, num tdee, int adjustmentKcal, int kcal, num proteinG, num carbsG, num fatG
});


$NutritionCalculationInputsCopyWith<$Res> get inputs;

}
/// @nodoc
class _$NutritionCalculationCopyWithImpl<$Res>
    implements $NutritionCalculationCopyWith<$Res> {
  _$NutritionCalculationCopyWithImpl(this._self, this._then);

  final NutritionCalculation _self;
  final $Res Function(NutritionCalculation) _then;

/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? formula = null,Object? inputs = null,Object? bmr = null,Object? tdee = null,Object? adjustmentKcal = null,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(NutritionCalculation(
formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as BmrFormula,inputs: null == inputs ? _self.inputs : inputs // ignore: cast_nullable_to_non_nullable
as NutritionCalculationInputs,bmr: null == bmr ? _self.bmr : bmr // ignore: cast_nullable_to_non_nullable
as num,tdee: null == tdee ? _self.tdee : tdee // ignore: cast_nullable_to_non_nullable
as num,adjustmentKcal: null == adjustmentKcal ? _self.adjustmentKcal : adjustmentKcal // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}
/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationInputsCopyWith<$Res> get inputs {
  
  return $NutritionCalculationInputsCopyWith<$Res>(_self.inputs, (value) {
    return _then(_self.copyWith(inputs: value));
  });
}
}


/// Adds pattern-matching-related methods to [NutritionCalculation].
extension NutritionCalculationPatterns on NutritionCalculation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionCalculation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionCalculation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionCalculation value)  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionCalculation value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BmrFormula formula,  NutritionCalculationInputs inputs,  num bmr,  num tdee,  int adjustmentKcal,  int kcal,  num proteinG,  num carbsG,  num fatG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionCalculation() when $default != null:
return $default(_that.formula,_that.inputs,_that.bmr,_that.tdee,_that.adjustmentKcal,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BmrFormula formula,  NutritionCalculationInputs inputs,  num bmr,  num tdee,  int adjustmentKcal,  int kcal,  num proteinG,  num carbsG,  num fatG)  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculation():
return $default(_that.formula,_that.inputs,_that.bmr,_that.tdee,_that.adjustmentKcal,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BmrFormula formula,  NutritionCalculationInputs inputs,  num bmr,  num tdee,  int adjustmentKcal,  int kcal,  num proteinG,  num carbsG,  num fatG)?  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculation() when $default != null:
return $default(_that.formula,_that.inputs,_that.bmr,_that.tdee,_that.adjustmentKcal,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionCalculation implements NutritionCalculation {
  const _NutritionCalculation({required this.formula, required this.inputs, required this.bmr, required this.tdee, required this.adjustmentKcal, required this.kcal, required this.proteinG, required this.carbsG, required this.fatG});
  factory _NutritionCalculation.fromJson(Map<String, dynamic> json) => _$NutritionCalculationFromJson(json);

@override final  BmrFormula formula;
@override final  NutritionCalculationInputs inputs;
/// kcal/day, one decimal.
@override final  num bmr;
/// kcal/day, one decimal.
@override final  num tdee;
@override final  int adjustmentKcal;
@override final  int kcal;
@override final  num proteinG;
@override final  num carbsG;
@override final  num fatG;

/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionCalculationCopyWith<_NutritionCalculation> get copyWith => __$NutritionCalculationCopyWithImpl<_NutritionCalculation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionCalculationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionCalculation&&(identical(other.formula, formula) || other.formula == formula)&&(identical(other.inputs, inputs) || other.inputs == inputs)&&(identical(other.bmr, bmr) || other.bmr == bmr)&&(identical(other.tdee, tdee) || other.tdee == tdee)&&(identical(other.adjustmentKcal, adjustmentKcal) || other.adjustmentKcal == adjustmentKcal)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,formula,inputs,bmr,tdee,adjustmentKcal,kcal,proteinG,carbsG,fatG);
}

@override
String toString() {
    return 'NutritionCalculation(formula: $formula, inputs: $inputs, bmr: $bmr, tdee: $tdee, adjustmentKcal: $adjustmentKcal, kcal: $kcal, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG)';
}


}

/// @nodoc
abstract mixin class _$NutritionCalculationCopyWith<$Res> implements $NutritionCalculationCopyWith<$Res> {
  factory _$NutritionCalculationCopyWith(_NutritionCalculation value, $Res Function(_NutritionCalculation) _then) = __$NutritionCalculationCopyWithImpl;
@override @useResult
$Res call({
 BmrFormula formula, NutritionCalculationInputs inputs, num bmr, num tdee, int adjustmentKcal, int kcal, num proteinG, num carbsG, num fatG
});


@override $NutritionCalculationInputsCopyWith<$Res> get inputs;

}
/// @nodoc
class __$NutritionCalculationCopyWithImpl<$Res>
    implements _$NutritionCalculationCopyWith<$Res> {
  __$NutritionCalculationCopyWithImpl(this._self, this._then);

  final _NutritionCalculation _self;
  final $Res Function(_NutritionCalculation) _then;

/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? formula = null,Object? inputs = null,Object? bmr = null,Object? tdee = null,Object? adjustmentKcal = null,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(_NutritionCalculation(
formula: null == formula ? _self.formula : formula // ignore: cast_nullable_to_non_nullable
as BmrFormula,inputs: null == inputs ? _self.inputs : inputs // ignore: cast_nullable_to_non_nullable
as NutritionCalculationInputs,bmr: null == bmr ? _self.bmr : bmr // ignore: cast_nullable_to_non_nullable
as num,tdee: null == tdee ? _self.tdee : tdee // ignore: cast_nullable_to_non_nullable
as num,adjustmentKcal: null == adjustmentKcal ? _self.adjustmentKcal : adjustmentKcal // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

/// Create a copy of NutritionCalculation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationInputsCopyWith<$Res> get inputs {
  
  return $NutritionCalculationInputsCopyWith<$Res>(_self.inputs, (value) {
    return _then(_self.copyWith(inputs: value));
  });
}
}

// dart format on
