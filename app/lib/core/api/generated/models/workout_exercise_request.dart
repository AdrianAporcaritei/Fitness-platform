// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_set_request.dart';

part 'workout_exercise_request.freezed.dart';
part 'workout_exercise_request.g.dart';

@Freezed()
abstract class WorkoutExerciseRequest with _$WorkoutExerciseRequest {
  const factory WorkoutExerciseRequest({
    /// A global exercise or one of the coach's own, not deleted.
    required String exerciseId,

    /// 1 to 20 entries, in order.
    required List<WorkoutSetRequest> sets,

    /// Consecutive entries sharing a number form a superset; a group needs at least two entries.
    int? supersetGroup,
    int? restSeconds,

    /// Trimmed; blank is stored as null.
    String? coachNotes,
  }) = _WorkoutExerciseRequest;
  
  factory WorkoutExerciseRequest.fromJson(Map<String, Object?> json) => _$WorkoutExerciseRequestFromJson(json);
}
