// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'assign_workout_plan_request.freezed.dart';
part 'assign_workout_plan_request.g.dart';

@Freezed()
abstract class AssignWorkoutPlanRequest with _$AssignWorkoutPlanRequest {
  const factory AssignWorkoutPlanRequest({
    /// An ACTIVE client of the coach.
    required String clientId,

    /// Must be a Monday.
    required DateTime startDate,
  }) = _AssignWorkoutPlanRequest;
  
  factory AssignWorkoutPlanRequest.fromJson(Map<String, Object?> json) => _$AssignWorkoutPlanRequestFromJson(json);
}
