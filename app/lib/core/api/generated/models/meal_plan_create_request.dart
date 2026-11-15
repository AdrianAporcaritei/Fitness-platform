// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_plan_create_request.freezed.dart';
part 'meal_plan_create_request.g.dart';

@Freezed()
abstract class MealPlanCreateRequest with _$MealPlanCreateRequest {
  const factory MealPlanCreateRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,
    @Default(7)
    int cycleDays,

    /// Trimmed; blank is stored as null.
    String? description,
  }) = _MealPlanCreateRequest;
  
  factory MealPlanCreateRequest.fromJson(Map<String, Object?> json) => _$MealPlanCreateRequestFromJson(json);
}
