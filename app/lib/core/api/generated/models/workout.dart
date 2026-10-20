// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_exercise.dart';

part 'workout.freezed.dart';
part 'workout.g.dart';

@Freezed()
abstract class Workout with _$Workout {
  const factory Workout({
    required String id,
    required String name,
    required List<WorkoutExercise> exercises,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? description,
  }) = _Workout;
  
  factory Workout.fromJson(Map<String, Object?> json) => _$WorkoutFromJson(json);
}
