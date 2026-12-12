// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attention_item.dart';
import 'dashboard_clients.dart';
import 'dashboard_food_today.dart';
import 'dashboard_week.dart';
import 'today_workout.dart';

part 'coach_dashboard.freezed.dart';
part 'coach_dashboard.g.dart';

@Freezed()
abstract class CoachDashboard with _$CoachDashboard {
  const factory CoachDashboard({
    required DashboardClients clients,
    required DashboardWeek week,
    required DashboardFoodToday foodToday,

    /// The coach's workouts dated on each ACTIVE client's today, any status. By start time (untimed last), then client name, then creation order.
    required List<TodayWorkout> today,

    /// Items that need the coach, already sorted. Clients first, then invitations.
    required List<AttentionItem> attention,
  }) = _CoachDashboard;
  
  factory CoachDashboard.fromJson(Map<String, Object?> json) => _$CoachDashboardFromJson(json);
}
