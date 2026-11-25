// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_calculation_inputs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionCalculationInputs _$NutritionCalculationInputsFromJson(
  Map<String, dynamic> json,
) => _NutritionCalculationInputs(
  weightKg: json['weightKg'] as num,
  weightMeasuredOn: DateTime.parse(json['weightMeasuredOn'] as String),
  heightCm: json['heightCm'] as num,
  ageYears: (json['ageYears'] as num).toInt(),
  sex: Sex.fromJson(json['sex'] as String),
  activityLevel: ActivityLevel.fromJson(json['activityLevel'] as String),
  adjustmentPct: (json['adjustmentPct'] as num).toInt(),
  proteinGPerKg: json['proteinGPerKg'] as num,
  fatGPerKg: json['fatGPerKg'] as num,
  bodyFatPct: json['bodyFatPct'] as num?,
  bodyFatMeasuredOn: json['bodyFatMeasuredOn'] == null
      ? null
      : DateTime.parse(json['bodyFatMeasuredOn'] as String),
);

Map<String, dynamic> _$NutritionCalculationInputsToJson(
  _NutritionCalculationInputs instance,
) => <String, dynamic>{
  'weightKg': instance.weightKg,
  'weightMeasuredOn': instance.weightMeasuredOn.toIso8601String(),
  'heightCm': instance.heightCm,
  'ageYears': instance.ageYears,
  'sex': instance.sex.toJson(),
  'activityLevel': instance.activityLevel.toJson(),
  'adjustmentPct': instance.adjustmentPct,
  'proteinGPerKg': instance.proteinGPerKg,
  'fatGPerKg': instance.fatGPerKg,
  'bodyFatPct': instance.bodyFatPct,
  'bodyFatMeasuredOn': instance.bodyFatMeasuredOn?.toIso8601String(),
};
