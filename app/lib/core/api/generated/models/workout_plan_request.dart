// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_plan_request.freezed.dart';
part 'workout_plan_request.g.dart';

@Freezed()
abstract class WorkoutPlanRequest with _$WorkoutPlanRequest {
  const factory WorkoutPlanRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,

    /// Trimmed; blank is stored as null.
    String? description,
  }) = _WorkoutPlanRequest;
  
  factory WorkoutPlanRequest.fromJson(Map<String, Object?> json) => _$WorkoutPlanRequestFromJson(json);
}
