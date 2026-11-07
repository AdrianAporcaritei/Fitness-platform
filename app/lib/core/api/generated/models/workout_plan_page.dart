// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_plan_summary.dart';

part 'workout_plan_page.freezed.dart';
part 'workout_plan_page.g.dart';

@Freezed()
abstract class WorkoutPlanPage with _$WorkoutPlanPage {
  const factory WorkoutPlanPage({
    required List<WorkoutPlanSummary> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _WorkoutPlanPage;
  
  factory WorkoutPlanPage.fromJson(Map<String, Object?> json) => _$WorkoutPlanPageFromJson(json);
}
