// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_plan_summary.freezed.dart';
part 'meal_plan_summary.g.dart';

@Freezed()
abstract class MealPlanSummary with _$MealPlanSummary {
  const factory MealPlanSummary({
    required String id,
    required String name,
    required String? description,
    required int cycleDays,
    required DateTime updatedAt,
  }) = _MealPlanSummary;
  
  factory MealPlanSummary.fromJson(Map<String, Object?> json) => _$MealPlanSummaryFromJson(json);
}
