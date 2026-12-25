// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_summary.dart';

part 'today_workout.freezed.dart';
part 'today_workout.g.dart';

@Freezed()
abstract class TodayWorkout with _$TodayWorkout {
  const factory TodayWorkout({
    required String clientId,
    required String clientName,
    required ClientWorkoutSummary workout,
    String? clientAvatar,
  }) = _TodayWorkout;
  
  factory TodayWorkout.fromJson(Map<String, Object?> json) => _$TodayWorkoutFromJson(json);
}
