// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_workout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlanWorkout _$PlanWorkoutFromJson(Map<String, dynamic> json) => _PlanWorkout(
  id: json['id'] as String,
  name: json['name'] as String,
  exercises: (json['exercises'] as List<dynamic>)
      .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  planId: json['planId'] as String,
  planName: json['planName'] as String,
  dayIndex: (json['dayIndex'] as num).toInt(),
  status: WorkoutStatus.fromJson(json['status'] as String),
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  clientNotes: json['clientNotes'] as String?,
  perceivedExertion: (json['perceivedExertion'] as num?)?.toInt(),
  rating: (json['rating'] as num?)?.toInt(),
  missed: json['missed'] as bool,
  description: json['description'] as String?,
);

Map<String, dynamic> _$PlanWorkoutToJson(_PlanWorkout instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'planId': instance.planId,
      'planName': instance.planName,
      'dayIndex': instance.dayIndex,
      'status': instance.status.toJson(),
      'startedAt': instance.startedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
      'clientNotes': instance.clientNotes,
      'perceivedExertion': instance.perceivedExertion,
      'rating': instance.rating,
      'missed': instance.missed,
      'description': instance.description,
    };
