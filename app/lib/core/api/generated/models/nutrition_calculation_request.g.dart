// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_calculation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionCalculationRequest _$NutritionCalculationRequestFromJson(
  Map<String, dynamic> json,
) => _NutritionCalculationRequest(
  adjustmentPct: (json['adjustmentPct'] as num?)?.toInt(),
  proteinGPerKg: json['proteinGPerKg'] as num?,
  fatGPerKg: json['fatGPerKg'] as num?,
);

Map<String, dynamic> _$NutritionCalculationRequestToJson(
  _NutritionCalculationRequest instance,
) => <String, dynamic>{
  'adjustmentPct': instance.adjustmentPct,
  'proteinGPerKg': instance.proteinGPerKg,
  'fatGPerKg': instance.fatGPerKg,
};
