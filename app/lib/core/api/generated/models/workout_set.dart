// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'set_type.dart';

part 'workout_set.freezed.dart';
part 'workout_set.g.dart';

@Freezed()
abstract class WorkoutSet with _$WorkoutSet {
  const factory WorkoutSet({
    required SetType setType,
    required int reps,
    num? weightKg,
    num? rpe,
  }) = _WorkoutSet;
  
  factory WorkoutSet.fromJson(Map<String, Object?> json) => _$WorkoutSetFromJson(json);
}
