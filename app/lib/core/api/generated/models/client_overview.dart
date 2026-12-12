// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_summary.dart';
import 'overview_day.dart';
import 'overview_week.dart';
import 'overview_weight.dart';

part 'client_overview.freezed.dart';
part 'client_overview.g.dart';

@Freezed()
abstract class ClientOverview with _$ClientOverview {
  const factory ClientOverview({
    /// The chosen day.
    required DateTime date,

    /// The client's today.
    required DateTime today,

    /// Monday of the chosen day's week.
    required DateTime weekStart,

    /// True when the viewer is the client and has an ACTIVE relationship with a coach.
    required bool canAct,

    /// Client viewer only, else null. The current coach's workout in progress, on any date.
    required ClientWorkoutSummary? inProgress,
    required OverviewDay day,
    required OverviewWeek week,

    /// Latest weigh-in on or before `date`; null when there is none.
    required OverviewWeight? weight,
  }) = _ClientOverview;
  
  factory ClientOverview.fromJson(Map<String, Object?> json) => _$ClientOverviewFromJson(json);
}
