// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'current_relationship_status.dart';
import 'workout_status.dart';

part 'calendar_entry.freezed.dart';
part 'calendar_entry.g.dart';

@Freezed()
abstract class CalendarEntry with _$CalendarEntry {
  const factory CalendarEntry({
    required String id,
    required DateTime date,

    /// The start time as HH:mm (24-hour, the client's wall-clock time), or null when untimed. Set together with durationMinutes.
    required String? startTime,

    /// Duration in minutes, or null when untimed. Set together with startTime; start plus duration ends by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
    required int? durationMinutes,
    required String workoutName,
    required String clientId,
    required String clientFirstName,
    required String clientLastName,
    required WorkoutStatus status,
    required CurrentRelationshipStatus relationshipStatus,

    /// The client plan this workout belongs to; null for a plain booking.
    required String? planId,
    required String? planName,

    /// Position in the plan (0 is the first Monday); null for a plain booking.
    required int? dayIndex,

    /// True for a PLANNED workout dated before the client's today.
    required bool missed,

    /// The client's rating, 1-5.
    required int? rating,
  }) = _CalendarEntry;
  
  factory CalendarEntry.fromJson(Map<String, Object?> json) => _$CalendarEntryFromJson(json);
}
