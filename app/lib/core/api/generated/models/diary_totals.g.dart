// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_totals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryTotals _$DiaryTotalsFromJson(Map<String, dynamic> json) => _DiaryTotals(
  eaten: Nutrients.fromJson(json['eaten'] as Map<String, dynamic>),
  planned: json['planned'] == null
      ? null
      : Nutrients.fromJson(json['planned'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DiaryTotalsToJson(_DiaryTotals instance) =>
    <String, dynamic>{
      'eaten': instance.eaten.toJson(),
      'planned': instance.planned?.toJson(),
    };
