// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_workout_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlanWorkoutSummary _$PlanWorkoutSummaryFromJson(Map<String, dynamic> json) =>
    _PlanWorkoutSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      dayIndex: (json['dayIndex'] as num).toInt(),
      exerciseCount: (json['exerciseCount'] as num).toInt(),
      scheduledDate: json['scheduledDate'] == null
          ? null
          : DateTime.parse(json['scheduledDate'] as String),
      status: WorkoutStatus.fromJson(json['status'] as String),
      missed: json['missed'] as bool,
      rating: (json['rating'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PlanWorkoutSummaryToJson(_PlanWorkoutSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dayIndex': instance.dayIndex,
      'exerciseCount': instance.exerciseCount,
      'scheduledDate': instance.scheduledDate?.toIso8601String(),
      'status': instance.status.toJson(),
      'missed': instance.missed,
      'rating': instance.rating,
    };
