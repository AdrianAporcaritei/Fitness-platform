// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'day_target.dart';
import 'nutrients.dart';
import 'overview_extras.dart';
import 'overview_meal.dart';
import 'overview_workout.dart';

part 'overview_day.freezed.dart';
part 'overview_day.g.dart';

@Freezed()
abstract class OverviewDay with _$OverviewDay {
  const factory OverviewDay({
    required Nutrients eaten,

    /// The nutrition target in force on `date`; null when none covers it.
    required DayTarget? target,

    /// On a day with a plan, one entry per plan meal. Without a plan, one per meal type that has diary entries.
    required List<OverviewMeal> meals,
    required OverviewExtras extras,

    /// The day's workouts, by start time (untimed last), then creation order. For the client viewer the one in progress is left out (it is `inProgress`); for a coach it is included.
    required List<OverviewWorkout> workouts,

    /// Missed workouts (PLANNED in the past). Empty unless the viewer is the client and `date` is the client's today.
    required List<OverviewWorkout> missed,
  }) = _OverviewDay;
  
  factory OverviewDay.fromJson(Map<String, Object?> json) => _$OverviewDayFromJson(json);
}
