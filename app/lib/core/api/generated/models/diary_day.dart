// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_meal_day.dart';
import 'day_target.dart';
import 'diary_entry.dart';
import 'diary_totals.dart';

part 'diary_day.freezed.dart';
part 'diary_day.g.dart';

@Freezed()
abstract class DiaryDay with _$DiaryDay {
  const factory DiaryDay({
    required DateTime date,

    /// The client's today.
    required DateTime today,

    /// True when the caller is the client and `today - 7 <= date <= today`.
    required bool loggable,

    /// True when the caller is the client, the date is loggable, the day has a plan, and the client's current relationship is ACTIVE with that plan's coach.
    required bool mealsTickable,

    /// The plan day; null when no plan day is visible on that date.
    required ClientMealDay? mealDay,

    /// Ordered by meal type (BREAKFAST, LUNCH, DINNER, SNACK) then position.
    required List<DiaryEntry> extras,
    required String? notes,
    required DiaryTotals totals,

    /// The nutrition target in force on `date`; null when none covers it.
    required DayTarget? target,
  }) = _DiaryDay;
  
  factory DiaryDay.fromJson(Map<String, Object?> json) => _$DiaryDayFromJson(json);
}
