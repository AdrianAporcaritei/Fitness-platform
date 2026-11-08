// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_status.dart';

part 'client_workout_summary.freezed.dart';
part 'client_workout_summary.g.dart';

@Freezed()
abstract class ClientWorkoutSummary with _$ClientWorkoutSummary {
  const factory ClientWorkoutSummary({
    required String id,
    required String name,
    required DateTime scheduledDate,

    /// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed.
    required String? startTime,
    required int? durationMinutes,
    required WorkoutStatus status,

    /// True for a PLANNED workout dated before the client's today.
    required bool missed,

    /// The client plan this workout belongs to; null for a plain booking.
    required String? planName,
    required int exerciseCount,
    required int setCount,
    required int doneSetCount,
    required int? perceivedExertion,
    required int? rating,
  }) = _ClientWorkoutSummary;
  
  factory ClientWorkoutSummary.fromJson(Map<String, Object?> json) => _$ClientWorkoutSummaryFromJson(json);
}
