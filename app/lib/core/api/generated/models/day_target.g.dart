// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_target.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DayTarget _$DayTargetFromJson(Map<String, dynamic> json) => _DayTarget(
  kcal: (json['kcal'] as num).toInt(),
  proteinG: json['proteinG'] as num,
  carbsG: json['carbsG'] as num,
  fatG: json['fatG'] as num,
);

Map<String, dynamic> _$DayTargetToJson(_DayTarget instance) =>
    <String, dynamic>{
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
    };
