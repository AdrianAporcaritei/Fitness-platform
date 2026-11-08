// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_status.dart';

part 'plan_workout_summary.freezed.dart';
part 'plan_workout_summary.g.dart';

@Freezed()
abstract class PlanWorkoutSummary with _$PlanWorkoutSummary {
  const factory PlanWorkoutSummary({
    required String id,
    required String name,

    /// (week - 1) * 7 + weekday, where weekday 0 is Monday.
    required int dayIndex,
    required int exerciseCount,

    /// startDate + dayIndex on a client plan; null on a template.
    required DateTime? scheduledDate,
    required WorkoutStatus status,

    /// True for a PLANNED workout dated before the client's today.
    required bool missed,

    /// The client's rating, 1-5.
    required int? rating,
  }) = _PlanWorkoutSummary;
  
  factory PlanWorkoutSummary.fromJson(Map<String, Object?> json) => _$PlanWorkoutSummaryFromJson(json);
}
