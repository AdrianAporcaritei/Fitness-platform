// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_target_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionTargetRequest _$NutritionTargetRequestFromJson(
  Map<String, dynamic> json,
) => _NutritionTargetRequest(
  kcal: (json['kcal'] as num).toInt(),
  proteinG: json['proteinG'] as num,
  carbsG: json['carbsG'] as num,
  fatG: json['fatG'] as num,
  calculation: json['calculation'] == null
      ? null
      : NutritionCalculationRequest.fromJson(
          json['calculation'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$NutritionTargetRequestToJson(
  _NutritionTargetRequest instance,
) => <String, dynamic>{
  'kcal': instance.kcal,
  'proteinG': instance.proteinG,
  'carbsG': instance.carbsG,
  'fatG': instance.fatG,
  'calculation': instance.calculation?.toJson(),
};
