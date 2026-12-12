// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'overview_next_workout.freezed.dart';
part 'overview_next_workout.g.dart';

@Freezed()
abstract class OverviewNextWorkout with _$OverviewNextWorkout {
  const factory OverviewNextWorkout({
    required String id,
    required String name,
    required DateTime date,
  }) = _OverviewNextWorkout;
  
  factory OverviewNextWorkout.fromJson(Map<String, Object?> json) => _$OverviewNextWorkoutFromJson(json);
}
