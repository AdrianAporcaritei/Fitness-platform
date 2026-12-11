// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'exercise_line.freezed.dart';
part 'exercise_line.g.dart';

@Freezed()
abstract class ExerciseLine with _$ExerciseLine {
  const factory ExerciseLine({
    /// The exercise's name (exercise.name, not translated).
    required String name,

    /// Planned sets; for a COMPLETED workout the logged sets.
    required int sets,

    /// Set only when every set shares the same reps.
    required int? reps,

    /// Set only when every set shares the same weight.
    required num? kg,
  }) = _ExerciseLine;
  
  factory ExerciseLine.fromJson(Map<String, Object?> json) => _$ExerciseLineFromJson(json);
}
