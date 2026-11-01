// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_workout_request.freezed.dart';
part 'book_workout_request.g.dart';

@Freezed()
abstract class BookWorkoutRequest with _$BookWorkoutRequest {
  const factory BookWorkoutRequest({
    required String clientId,

    /// A workout of the coach's library.
    required String workoutId,
    required DateTime date,

    /// Start time as HH:mm (24-hour, the client's wall-clock time). Optional, but only together with durationMinutes.
    String? startTime,

    /// Duration in minutes (5 to 600). Optional, but only together with startTime; start plus duration must end by 24:00 (ending exactly at 24:00 is allowed, e.g. 23:00 with 60).
    int? durationMinutes,
  }) = _BookWorkoutRequest;
  
  factory BookWorkoutRequest.fromJson(Map<String, Object?> json) => _$BookWorkoutRequestFromJson(json);
}
