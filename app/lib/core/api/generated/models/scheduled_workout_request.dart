// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_exercise_request.dart';

part 'scheduled_workout_request.freezed.dart';
part 'scheduled_workout_request.g.dart';

@Freezed()
abstract class ScheduledWorkoutRequest with _$ScheduledWorkoutRequest {
  const factory ScheduledWorkoutRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,

    /// 1 to 30 entries, in order.
    required List<WorkoutExerciseRequest> exercises,
    required DateTime scheduledDate,

    /// Trimmed; blank is stored as null.
    String? description,
  }) = _ScheduledWorkoutRequest;
  
  factory ScheduledWorkoutRequest.fromJson(Map<String, Object?> json) => _$ScheduledWorkoutRequestFromJson(json);
}
