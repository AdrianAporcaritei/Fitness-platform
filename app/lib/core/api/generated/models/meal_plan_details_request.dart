// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_plan_details_request.freezed.dart';
part 'meal_plan_details_request.g.dart';

@Freezed()
abstract class MealPlanDetailsRequest with _$MealPlanDetailsRequest {
  const factory MealPlanDetailsRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,

    /// Trimmed; blank is stored as null.
    String? description,
  }) = _MealPlanDetailsRequest;
  
  factory MealPlanDetailsRequest.fromJson(Map<String, Object?> json) => _$MealPlanDetailsRequestFromJson(json);
}
