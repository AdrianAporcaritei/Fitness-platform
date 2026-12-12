// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_food_today.freezed.dart';
part 'dashboard_food_today.g.dart';

@Freezed()
abstract class DashboardFoodToday with _$DashboardFoodToday {
  const factory DashboardFoodToday({
    /// ACTIVE clients with a target today who logged food today.
    required int logged,

    /// ACTIVE clients with a nutrition target in force today.
    required int withTarget,
  }) = _DashboardFoodToday;
  
  factory DashboardFoodToday.fromJson(Map<String, Object?> json) => _$DashboardFoodTodayFromJson(json);
}
