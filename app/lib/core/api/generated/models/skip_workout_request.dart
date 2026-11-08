// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'skip_workout_request.freezed.dart';
part 'skip_workout_request.g.dart';

@Freezed()
abstract class SkipWorkoutRequest with _$SkipWorkoutRequest {
  const factory SkipWorkoutRequest({
    String? reason,
  }) = _SkipWorkoutRequest;
  
  factory SkipWorkoutRequest.fromJson(Map<String, Object?> json) => _$SkipWorkoutRequestFromJson(json);
}
