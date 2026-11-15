// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_plan_summary.dart';

part 'meal_plan_page.freezed.dart';
part 'meal_plan_page.g.dart';

@Freezed()
abstract class MealPlanPage with _$MealPlanPage {
  const factory MealPlanPage({
    required List<MealPlanSummary> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _MealPlanPage;
  
  factory MealPlanPage.fromJson(Map<String, Object?> json) => _$MealPlanPageFromJson(json);
}
