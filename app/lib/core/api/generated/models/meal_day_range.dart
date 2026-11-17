// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_day_summary.dart';

part 'meal_day_range.freezed.dart';
part 'meal_day_range.g.dart';

@Freezed()
abstract class MealDayRange with _$MealDayRange {
  const factory MealDayRange({
    /// The client's today.
    required DateTime today,
    required DateTime from,
    required DateTime to,

    /// Only dates with a visible plan day, ascending.
    required List<MealDaySummary> days,
  }) = _MealDayRange;
  
  factory MealDayRange.fromJson(Map<String, Object?> json) => _$MealDayRangeFromJson(json);
}
