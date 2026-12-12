// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_week_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewWeekDay _$OverviewWeekDayFromJson(Map<String, dynamic> json) =>
    _OverviewWeekDay(
      date: DateTime.parse(json['date'] as String),
      eatenKcal: json['eatenKcal'] as num?,
      targetKcal: (json['targetKcal'] as num?)?.toInt(),
      workoutCompleted: json['workoutCompleted'] as bool,
    );

Map<String, dynamic> _$OverviewWeekDayToJson(_OverviewWeekDay instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'eatenKcal': instance.eatenKcal,
      'targetKcal': instance.targetKcal,
      'workoutCompleted': instance.workoutCompleted,
    };
