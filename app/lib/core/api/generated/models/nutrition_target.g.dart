// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_target.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionTarget _$NutritionTargetFromJson(Map<String, dynamic> json) =>
    _NutritionTarget(
      id: json['id'] as String,
      validFrom: DateTime.parse(json['validFrom'] as String),
      kcal: (json['kcal'] as num).toInt(),
      proteinG: json['proteinG'] as num,
      carbsG: json['carbsG'] as num,
      fatG: json['fatG'] as num,
      origin: NutritionTargetOrigin.fromJson(json['origin'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      validTo: json['validTo'] == null
          ? null
          : DateTime.parse(json['validTo'] as String),
      setBy: json['setBy'] == null
          ? null
          : Author.fromJson(json['setBy'] as Map<String, dynamic>),
      calculation: json['calculation'] == null
          ? null
          : NutritionCalculation.fromJson(
              json['calculation'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$NutritionTargetToJson(_NutritionTarget instance) =>
    <String, dynamic>{
      'id': instance.id,
      'validFrom': instance.validFrom.toIso8601String(),
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
      'origin': instance.origin.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'validTo': instance.validTo?.toIso8601String(),
      'setBy': instance.setBy?.toJson(),
      'calculation': instance.calculation?.toJson(),
    };
