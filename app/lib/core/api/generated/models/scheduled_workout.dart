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

    /// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
    required String? startTime,

    /// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
    required int? durationMinutes,

    /// IANA time zone id from the client's account (for example Europe/Bucharest); startTime is wall-clock time in this zone.
    required String clientTimezone,
    required WorkoutStatus status,
    required CurrentRelationshipStatus relationshipStatus,

    /// The client plan this workout belongs to; null for a plain booking.
    required String? planId,
    required String? planName,

    /// Position in the plan (0 is the first Monday); null for a plain booking.
    required int? dayIndex,
    required DateTime? startedAt,
    required DateTime? completedAt,

    /// The client's skip reason or finishing comment.
    required String? clientNotes,

    /// The client's perceived exertion, 1-10.
    required int? perceivedExertion,

    /// The client's rating, 1-5.
    required int? rating,

    /// True for a PLANNED workout dated before the client's today.
    required bool missed,
    String? description,
  }) = _ScheduledWorkout;
  
  factory ScheduledWorkout.fromJson(Map<String, Object?> json) => _$ScheduledWorkoutFromJson(json);
}
