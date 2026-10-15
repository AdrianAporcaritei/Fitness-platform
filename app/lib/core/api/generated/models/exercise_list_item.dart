// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'equipment.dart';
import 'exercise_scope.dart';
import 'muscle_group.dart';

part 'exercise_list_item.freezed.dart';
part 'exercise_list_item.g.dart';

@Freezed()
abstract class ExerciseListItem with _$ExerciseListItem {
  const factory ExerciseListItem({
    required String id,
    required String name,
    required MuscleGroup primaryMuscleGroup,
    required List<MuscleGroup> secondaryMuscleGroups,
    required ExerciseScope scope,
    Equipment? equipment,
  }) = _ExerciseListItem;
  
  factory ExerciseListItem.fromJson(Map<String, Object?> json) => _$ExerciseListItemFromJson(json);
}
