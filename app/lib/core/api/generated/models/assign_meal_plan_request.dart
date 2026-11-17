// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'assign_meal_plan_request.freezed.dart';
part 'assign_meal_plan_request.g.dart';

@Freezed()
abstract class AssignMealPlanRequest with _$AssignMealPlanRequest {
  const factory AssignMealPlanRequest({
    required String clientId,

    /// Not before the client's today.
    required DateTime startDate,
    required int lengthDays,
  }) = _AssignMealPlanRequest;
  
  factory AssignMealPlanRequest.fromJson(Map<String, Object?> json) => _$AssignMealPlanRequestFromJson(json);
}
