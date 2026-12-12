// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_week.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewWeek _$OverviewWeekFromJson(Map<String, dynamic> json) =>
    _OverviewWeek(
      days: (json['days'] as List<dynamic>)
          .map((e) => OverviewWeekDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      workoutsCompleted: (json['workoutsCompleted'] as num).toInt(),
      workoutsScheduled: (json['workoutsScheduled'] as num).toInt(),
      next: json['next'] == null
          ? null
          : OverviewNextWorkout.fromJson(json['next'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$OverviewWeekToJson(_OverviewWeek instance) =>
    <String, dynamic>{
      'days': instance.days.map((e) => e.toJson()).toList(),
      'workoutsCompleted': instance.workoutsCompleted,
      'workoutsScheduled': instance.workoutsScheduled,
      'next': instance.next?.toJson(),
    };
