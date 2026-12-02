// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_range.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryRange _$DiaryRangeFromJson(Map<String, dynamic> json) => _DiaryRange(
  from: DateTime.parse(json['from'] as String),
  to: DateTime.parse(json['to'] as String),
  days: (json['days'] as List<dynamic>)
      .map((e) => DiaryDaySummary.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DiaryRangeToJson(_DiaryRange instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'days': instance.days.map((e) => e.toJson()).toList(),
    };
