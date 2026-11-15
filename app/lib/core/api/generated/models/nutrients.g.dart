// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrients.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Nutrients _$NutrientsFromJson(Map<String, dynamic> json) => _Nutrients(
  kcal: json['kcal'] as num,
  proteinG: json['proteinG'] as num,
  carbsG: json['carbsG'] as num,
  fatG: json['fatG'] as num,
  fibreG: json['fibreG'] as num,
);

Map<String, dynamic> _$NutrientsToJson(_Nutrients instance) =>
    <String, dynamic>{
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
      'fibreG': instance.fibreG,
    };
