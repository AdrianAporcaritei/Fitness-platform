// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_plan_day.dart';

part 'meal_plan.freezed.dart';
part 'meal_plan.g.dart';

@Freezed()
abstract class MealPlan with _$MealPlan {
  const factory MealPlan({
    required String id,
    required String name,
    required String? description,
    required int cycleDays,

    /// Ordered by dayIndex.
    required List<MealPlanDay> days,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _MealPlan;
  
  factory MealPlan.fromJson(Map<String, Object?> json) => _$MealPlanFromJson(json);
}
