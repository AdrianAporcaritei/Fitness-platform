// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal.dart';
import 'nutrients.dart';

part 'meal_plan_day.freezed.dart';
part 'meal_plan_day.g.dart';

@Freezed()
abstract class MealPlanDay with _$MealPlanDay {
  const factory MealPlanDay({
    /// Zero-based.
    required int dayIndex,
    required String? notes,
    required List<Meal> meals,
    required Nutrients totals,
  }) = _MealPlanDay;
  
  factory MealPlanDay.fromJson(Map<String, Object?> json) => _$MealPlanDayFromJson(json);
}
