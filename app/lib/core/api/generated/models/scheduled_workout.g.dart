// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduled_workout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduledWorkout _$ScheduledWorkoutFromJson(Map<String, dynamic> json) =>
    _ScheduledWorkout(
      id: json['id'] as String,
      name: json['name'] as String,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      clientId: json['clientId'] as String,
      clientFirstName: json['clientFirstName'] as String,
      clientLastName: json['clientLastName'] as String,
      scheduledDate: DateTime.parse(json['scheduledDate'] as String),
      startTime: json['startTime'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      clientTimezone: json['clientTimezone'] as String,
      status: WorkoutStatus.fromJson(json['status'] as String),
      relationshipStatus: CurrentRelationshipStatus.fromJson(
        json['relationshipStatus'] as String,
      ),
      planId: json['planId'] as String?,
      planName: json['planName'] as String?,
      dayIndex: (json['dayIndex'] as num?)?.toInt(),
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

Map<String, dynamic> _$ScheduledWorkoutToJson(_ScheduledWorkout instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'clientId': instance.clientId,
      'clientFirstName': instance.clientFirstName,
      'clientLastName': instance.clientLastName,
      'scheduledDate': instance.scheduledDate.toIso8601String(),
      'startTime': instance.startTime,
      'durationMinutes': instance.durationMinutes,
      'clientTimezone': instance.clientTimezone,
      'status': instance.status.toJson(),
      'relationshipStatus': instance.relationshipStatus.toJson(),
      'planId': instance.planId,
      'planName': instance.planName,
      'dayIndex': instance.dayIndex,
      'startedAt': instance.startedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
      'clientNotes': instance.clientNotes,
      'perceivedExertion': instance.perceivedExertion,
      'rating': instance.rating,
      'missed': instance.missed,
      'description': instance.description,
    };
