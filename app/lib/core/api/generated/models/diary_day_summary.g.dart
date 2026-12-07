// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_day_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryDaySummary _$DiaryDaySummaryFromJson(Map<String, dynamic> json) =>
    _DiaryDaySummary(
      date: DateTime.parse(json['date'] as String),
      eaten: Nutrients.fromJson(json['eaten'] as Map<String, dynamic>),
      target: json['target'] == null
          ? null
          : DayTarget.fromJson(json['target'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DiaryDaySummaryToJson(_DiaryDaySummary instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'eaten': instance.eaten.toJson(),
      'target': instance.target?.toJson(),
    };
