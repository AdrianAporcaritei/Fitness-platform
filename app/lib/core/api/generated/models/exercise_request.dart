// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'equipment.dart';
import 'muscle_group.dart';

part 'exercise_request.freezed.dart';
part 'exercise_request.g.dart';

@Freezed()
abstract class ExerciseRequest with _$ExerciseRequest {
  const factory ExerciseRequest({
    /// Trimmed; 1 to 120 characters after trimming.
    required String name,
    required MuscleGroup primaryMuscleGroup,

    /// No duplicates and not containing the primary group. Defaults to empty.
    List<MuscleGroup>? secondaryMuscleGroups,
    Equipment? equipment,

    /// Defaults to empty.
    String? instructions,
  }) = _ExerciseRequest;
  
  factory ExerciseRequest.fromJson(Map<String, Object?> json) => _$ExerciseRequestFromJson(json);
}
