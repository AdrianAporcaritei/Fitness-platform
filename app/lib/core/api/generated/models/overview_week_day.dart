// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'overview_week_day.freezed.dart';
part 'overview_week_day.g.dart';

@Freezed()
abstract class OverviewWeekDay with _$OverviewWeekDay {
  const factory OverviewWeekDay({
    required DateTime date,

    /// Null for days after the client's today; 0 for past days with nothing eaten.
    required num? eatenKcal,

    /// The target in force on that day; null when none.
    required int? targetKcal,
    required bool workoutCompleted,
  }) = _OverviewWeekDay;
  
  factory OverviewWeekDay.fromJson(Map<String, Object?> json) => _$OverviewWeekDayFromJson(json);
}
