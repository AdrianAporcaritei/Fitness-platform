// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_meal_day_plan_status.dart';
import 'day_target.dart';
import 'meal.dart';
import 'nutrients.dart';

part 'client_meal_day.freezed.dart';
part 'client_meal_day.g.dart';

@Freezed()
abstract class ClientMealDay with _$ClientMealDay {
  const factory ClientMealDay({
    required DateTime date,

    /// The client's today.
    required DateTime today,
    required String planId,
    required String planName,
    required ClientMealDayPlanStatus planStatus,

    /// Zero-based, startDate + dayIndex = date.
    required int dayIndex,
    required String? notes,

    /// Whether the caller can edit this day now (write access, own plan, and inside the edit window).
    required bool editable,
    required List<Meal> meals,
    required Nutrients totals,

    /// The nutrition target in force on `date`; null when none covers it.
    DayTarget? target,
  }) = _ClientMealDay;
  
  factory ClientMealDay.fromJson(Map<String, Object?> json) => _$ClientMealDayFromJson(json);
}
