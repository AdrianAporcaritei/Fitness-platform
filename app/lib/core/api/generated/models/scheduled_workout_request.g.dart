// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduled_workout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduledWorkoutRequest _$ScheduledWorkoutRequestFromJson(
  Map<String, dynamic> json,
) => _ScheduledWorkoutRequest(
  name: json['name'] as String,
  exercises: (json['exercises'] as List<dynamic>)
      .map((e) => WorkoutExerciseRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  scheduledDate: DateTime.parse(json['scheduledDate'] as String),
  description: json['description'] as String?,
);

Map<String, dynamic> _$ScheduledWorkoutRequestToJson(
  _ScheduledWorkoutRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'exercises': instance.exercises.map((e) => e.toJson()).toList(),
  'scheduledDate': instance.scheduledDate.toIso8601String(),
  'description': instance.description,
};
