// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'overview_next_workout.dart';
import 'overview_week_day.dart';

part 'overview_week.freezed.dart';
part 'overview_week.g.dart';

@Freezed()
abstract class OverviewWeek with _$OverviewWeek {
  const factory OverviewWeek({
    /// Always 7 items, Monday to Sunday.
    required List<OverviewWeekDay> days,
    required int workoutsCompleted,

    /// All workouts in the week, any status.
    required int workoutsScheduled,

    /// The first PLANNED workout from the client's today on, in any week; null when none.
    required OverviewNextWorkout? next,
  }) = _OverviewWeek;
  
  factory OverviewWeek.fromJson(Map<String, Object?> json) => _$OverviewWeekFromJson(json);
}
