// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_plan_summary.freezed.dart';
part 'workout_plan_summary.g.dart';

@Freezed()
abstract class WorkoutPlanSummary with _$WorkoutPlanSummary {
  const factory WorkoutPlanSummary({
    required String id,
    required String name,
    required String? description,
    required int weeks,
    required int workoutCount,
    required DateTime updatedAt,
  }) = _WorkoutPlanSummary;
  
  factory WorkoutPlanSummary.fromJson(Map<String, Object?> json) => _$WorkoutPlanSummaryFromJson(json);
}
