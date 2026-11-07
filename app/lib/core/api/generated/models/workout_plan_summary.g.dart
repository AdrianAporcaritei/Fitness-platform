// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_plan_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutPlanSummary _$WorkoutPlanSummaryFromJson(Map<String, dynamic> json) =>
    _WorkoutPlanSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      weeks: (json['weeks'] as num).toInt(),
      workoutCount: (json['workoutCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$WorkoutPlanSummaryToJson(_WorkoutPlanSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'weeks': instance.weeks,
      'workoutCount': instance.workoutCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
