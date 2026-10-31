// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'current_relationship_status.dart';
import 'workout_exercise.dart';
import 'workout_status.dart';

part 'scheduled_workout.freezed.dart';
part 'scheduled_workout.g.dart';

@Freezed()
abstract class ScheduledWorkout with _$ScheduledWorkout {
  const factory ScheduledWorkout({
    required String id,
    required String name,
    required List<WorkoutExercise> exercises,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String clientId,
    required String clientFirstName,
    required String clientLastName,
    required DateTime scheduledDate,
    required WorkoutStatus status,
    required CurrentRelationshipStatus relationshipStatus,
    String? description,
  }) = _ScheduledWorkout;
  
  factory ScheduledWorkout.fromJson(Map<String, Object?> json) => _$ScheduledWorkoutFromJson(json);
}
