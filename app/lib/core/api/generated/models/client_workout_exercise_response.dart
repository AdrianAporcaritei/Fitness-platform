// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_set_response.dart';
import 'last_time.dart';

part 'client_workout_exercise_response.freezed.dart';
part 'client_workout_exercise_response.g.dart';

@Freezed()
abstract class ClientWorkoutExerciseResponse with _$ClientWorkoutExerciseResponse {
  const factory ClientWorkoutExerciseResponse({
    required String id,
    required String exerciseId,
    required String exerciseName,
    required int position,
    required int? supersetGroup,
    required int? restSeconds,
    required String? coachNotes,
    required LastTime? lastTime,
    required List<ClientWorkoutSetResponse> sets,
  }) = _ClientWorkoutExerciseResponse;
  
  factory ClientWorkoutExerciseResponse.fromJson(Map<String, Object?> json) => _$ClientWorkoutExerciseResponseFromJson(json);
}
