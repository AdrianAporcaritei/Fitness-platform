// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_request.dart';

part 'meal_plan_day_request.freezed.dart';
part 'meal_plan_day_request.g.dart';

@Freezed()
abstract class MealPlanDayRequest with _$MealPlanDayRequest {
  const factory MealPlanDayRequest({
    /// In order; a day may have no meals.
    required List<MealRequest> meals,

    /// Trimmed; blank is stored as null.
    String? notes,
  }) = _MealPlanDayRequest;
  
  factory MealPlanDayRequest.fromJson(Map<String, Object?> json) => _$MealPlanDayRequestFromJson(json);
}
