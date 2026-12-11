// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_summary.dart';
import 'exercise_line.dart';

part 'overview_workout.freezed.dart';
part 'overview_workout.g.dart';

@Freezed()
abstract class OverviewWorkout with _$OverviewWorkout {
  const factory OverviewWorkout({
    required ClientWorkoutSummary workout,
    required List<ExerciseLine> exercises,

    /// Exercises beyond the first 3.
    required int moreExercises,
  }) = _OverviewWorkout;
  
  factory OverviewWorkout.fromJson(Map<String, Object?> json) => _$OverviewWorkoutFromJson(json);
}
