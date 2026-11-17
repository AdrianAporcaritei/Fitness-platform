// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'nutrients.dart';

part 'meal_day_summary.freezed.dart';
part 'meal_day_summary.g.dart';

@Freezed()
abstract class MealDaySummary with _$MealDaySummary {
  const factory MealDaySummary({
    required DateTime date,
    required String planId,
    required Nutrients totals,
  }) = _MealDaySummary;
  
  factory MealDaySummary.fromJson(Map<String, Object?> json) => _$MealDaySummaryFromJson(json);
}
