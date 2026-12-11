// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_type.dart';

part 'overview_meal.freezed.dart';
part 'overview_meal.g.dart';

@Freezed()
abstract class OverviewMeal with _$OverviewMeal {
  const factory OverviewMeal({
    /// The plan meal's name; null on a day without a plan (the app shows the meal-type label).
    required String? name,
    required MealType mealType,

    /// Names of the first 3 foods (non-removed items).
    required List<String> foods,

    /// Foods beyond the first 3.
    required int moreFoods,
    required num kcal,

    /// The meal is ticked; always true on a day without a plan.
    required bool eaten,
  }) = _OverviewMeal;
  
  factory OverviewMeal.fromJson(Map<String, Object?> json) => _$OverviewMealFromJson(json);
}
