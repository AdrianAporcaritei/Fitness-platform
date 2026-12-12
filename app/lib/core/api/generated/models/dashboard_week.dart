// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_week.freezed.dart';
part 'dashboard_week.g.dart';

/// Across ACTIVE clients, each client's own Monday to Sunday week.
@Freezed()
abstract class DashboardWeek with _$DashboardWeek {
  const factory DashboardWeek({
    /// COMPLETED workouts among the scheduled ones.
    required int workoutsCompleted,

    /// All the coach's workouts dated in the week, any status.
    required int workoutsScheduled,
  }) = _DashboardWeek;
  
  factory DashboardWeek.fromJson(Map<String, Object?> json) => _$DashboardWeekFromJson(json);
}
