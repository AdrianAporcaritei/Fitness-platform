// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_meal_plan_status.dart';

part 'client_meal_plan.freezed.dart';
part 'client_meal_plan.g.dart';

@Freezed()
abstract class ClientMealPlan with _$ClientMealPlan {
  const factory ClientMealPlan({
    required String id,
    required String name,

    /// The template it was copied from; null once that template is deleted.
    required String? templateId,

    /// Length of the template's cycle at assign time.
    required int cycleDays,
    required DateTime startDate,

    /// startDate + lengthDays - 1.
    required DateTime endDate,
    required int lengthDays,
    required ClientMealPlanStatus status,
    required DateTime? endedAt,
    required DateTime createdAt,
  }) = _ClientMealPlan;
  
  factory ClientMealPlan.fromJson(Map<String, Object?> json) => _$ClientMealPlanFromJson(json);
}
