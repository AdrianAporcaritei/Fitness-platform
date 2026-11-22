// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_calculation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionCalculation _$NutritionCalculationFromJson(
  Map<String, dynamic> json,
) => _NutritionCalculation(
  formula: BmrFormula.fromJson(json['formula'] as String),
  inputs: NutritionCalculationInputs.fromJson(
    json['inputs'] as Map<String, dynamic>,
  ),
  bmr: json['bmr'] as num,
  tdee: json['tdee'] as num,
  adjustmentKcal: (json['adjustmentKcal'] as num).toInt(),
  kcal: (json['kcal'] as num).toInt(),
  proteinG: json['proteinG'] as num,
  carbsG: json['carbsG'] as num,
  fatG: json['fatG'] as num,
);

Map<String, dynamic> _$NutritionCalculationToJson(
  _NutritionCalculation instance,
) => <String, dynamic>{
  'formula': instance.formula.toJson(),
  'inputs': instance.inputs.toJson(),
  'bmr': instance.bmr,
  'tdee': instance.tdee,
  'adjustmentKcal': instance.adjustmentKcal,
  'kcal': instance.kcal,
  'proteinG': instance.proteinG,
  'carbsG': instance.carbsG,
  'fatG': instance.fatG,
};
