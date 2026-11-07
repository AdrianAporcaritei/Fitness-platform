// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'current_relationship_status.dart';
import 'workout_plan_status.dart';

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

    /// The client of a client plan; null on a template.
    required String? clientId,
    required String? clientFirstName,
    required String? clientLastName,

    /// First day (a Monday) of a client plan; null on a template.
    required DateTime? startDate,

    /// startDate + weeks * 7 - 1 (a Sunday); null on a template. Computed, unchanged when the plan is ended.
    required DateTime? endDate,
    required WorkoutPlanStatus? status,

    /// The template the client plan was copied from; null on a template, or when that template was deleted.
    required String? sourceTemplateId,

    /// The coach-client relationship of a client plan; null on a template.
    required CurrentRelationshipStatus? relationshipStatus,
  }) = _WorkoutPlanSummary;
  
  factory WorkoutPlanSummary.fromJson(Map<String, Object?> json) => _$WorkoutPlanSummaryFromJson(json);
}
