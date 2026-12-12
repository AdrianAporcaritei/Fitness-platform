// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_week.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardWeek _$DashboardWeekFromJson(Map<String, dynamic> json) =>
    _DashboardWeek(
      workoutsCompleted: (json['workoutsCompleted'] as num).toInt(),
      workoutsScheduled: (json['workoutsScheduled'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardWeekToJson(_DashboardWeek instance) =>
    <String, dynamic>{
      'workoutsCompleted': instance.workoutsCompleted,
      'workoutsScheduled': instance.workoutsScheduled,
    };
