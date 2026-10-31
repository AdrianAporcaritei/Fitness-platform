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
  }) = _BookWorkoutRequest;
  
  factory BookWorkoutRequest.fromJson(Map<String, Object?> json) => _$BookWorkoutRequestFromJson(json);
}
