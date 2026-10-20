// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'equipment.dart';
import 'exercise_scope.dart';
import 'muscle_group.dart';
import 'workout_set.dart';

part 'workout_exercise.freezed.dart';
part 'workout_exercise.g.dart';

@Freezed()
abstract class WorkoutExercise with _$WorkoutExercise {
  const factory WorkoutExercise({
    required String exerciseId,
    required String name,
    required MuscleGroup primaryMuscleGroup,
    required ExerciseScope scope,

    /// True when the coach's own exercise was soft-deleted after being added.
    required bool deleted,
    required List<WorkoutSet> sets,
    Equipment? equipment,
    int? supersetGroup,
    int? restSeconds,
    String? coachNotes,
  }) = _WorkoutExercise;
  
  factory WorkoutExercise.fromJson(Map<String, Object?> json) => _$WorkoutExerciseFromJson(json);
}
