// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'move_plan_workout_request.freezed.dart';
part 'move_plan_workout_request.g.dart';

@Freezed()
abstract class MovePlanWorkoutRequest with _$MovePlanWorkoutRequest {
  const factory MovePlanWorkoutRequest({
    /// Within the plan's weeks.
    required int dayIndex,
  }) = _MovePlanWorkoutRequest;
  
  factory MovePlanWorkoutRequest.fromJson(Map<String, Object?> json) => _$MovePlanWorkoutRequestFromJson(json);
}
