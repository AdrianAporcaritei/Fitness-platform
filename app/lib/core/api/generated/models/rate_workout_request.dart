// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'rate_workout_request.freezed.dart';
part 'rate_workout_request.g.dart';

@Freezed()
abstract class RateWorkoutRequest with _$RateWorkoutRequest {
  const factory RateWorkoutRequest({
    required int rating,
  }) = _RateWorkoutRequest;
  
  factory RateWorkoutRequest.fromJson(Map<String, Object?> json) => _$RateWorkoutRequestFromJson(json);
}
