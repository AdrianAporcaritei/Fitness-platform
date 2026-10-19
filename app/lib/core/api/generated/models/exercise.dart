// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'equipment.dart';
import 'exercise_scope.dart';
import 'muscle_group.dart';

part 'exercise.freezed.dart';
part 'exercise.g.dart';

@Freezed()
abstract class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required MuscleGroup primaryMuscleGroup,
    required List<MuscleGroup> secondaryMuscleGroups,
    required String instructions,
    required ExerciseScope scope,

    /// True for the coach's own soft-deleted exercise.
    required bool deleted,
    Equipment? equipment,

    /// Always null until the media slice.
    String? videoUrl,
  }) = _Exercise;
  
  factory Exercise.fromJson(Map<String, Object?> json) => _$ExerciseFromJson(json);
}
