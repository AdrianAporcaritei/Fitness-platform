// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_exercise.dart';
import 'workout_status.dart';

part 'plan_workout.freezed.dart';
part 'plan_workout.g.dart';

@Freezed()
abstract class PlanWorkout with _$PlanWorkout {
  const factory PlanWorkout({
    required String id,
    required String name,
    required List<WorkoutExercise> exercises,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String planId,
    required String planName,
    required int dayIndex,
    required WorkoutStatus status,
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
  }) = _PlanWorkout;
  
  factory PlanWorkout.fromJson(Map<String, Object?> json) => _$PlanWorkoutFromJson(json);
}
