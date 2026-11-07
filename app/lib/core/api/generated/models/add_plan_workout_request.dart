// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_plan_workout_request.freezed.dart';
part 'add_plan_workout_request.g.dart';

@Freezed()
abstract class AddPlanWorkoutRequest with _$AddPlanWorkoutRequest {
  const factory AddPlanWorkoutRequest({
    /// One of the coach's library workouts.
    required String libraryWorkoutId,

    /// Within the plan's weeks.
    required int dayIndex,
  }) = _AddPlanWorkoutRequest;
  
  factory AddPlanWorkoutRequest.fromJson(Map<String, Object?> json) => _$AddPlanWorkoutRequestFromJson(json);
}
