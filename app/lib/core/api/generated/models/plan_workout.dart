// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_exercise.dart';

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
    String? description,
  }) = _PlanWorkout;
  
  factory PlanWorkout.fromJson(Map<String, Object?> json) => _$PlanWorkoutFromJson(json);
}
