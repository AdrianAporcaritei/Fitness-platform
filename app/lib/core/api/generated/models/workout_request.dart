// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_exercise_request.dart';

part 'workout_request.freezed.dart';
part 'workout_request.g.dart';

@Freezed()
abstract class WorkoutRequest with _$WorkoutRequest {
  const factory WorkoutRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,

    /// 1 to 30 entries, in order.
    required List<WorkoutExerciseRequest> exercises,

    /// Trimmed; blank is stored as null.
    String? description,
  }) = _WorkoutRequest;
  
  factory WorkoutRequest.fromJson(Map<String, Object?> json) => _$WorkoutRequestFromJson(json);
}
