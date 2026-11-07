// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'plan_workout_summary.dart';

part 'workout_plan.freezed.dart';
part 'workout_plan.g.dart';

@Freezed()
abstract class WorkoutPlan with _$WorkoutPlan {
  const factory WorkoutPlan({
    required String id,
    required String name,
    required String? description,
    required int weeks,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// Ordered by dayIndex, then createdAt, then id.
    required List<PlanWorkoutSummary> workouts,
  }) = _WorkoutPlan;
  
  factory WorkoutPlan.fromJson(Map<String, Object?> json) => _$WorkoutPlanFromJson(json);
}
