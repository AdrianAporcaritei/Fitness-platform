// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'set_type.dart';

part 'workout_set_request.freezed.dart';
part 'workout_set_request.g.dart';

@Freezed()
abstract class WorkoutSetRequest with _$WorkoutSetRequest {
  const factory WorkoutSetRequest({
    required SetType setType,
    required int reps,

    /// Rounded to 2 decimals.
    num? weightKg,
    num? rpe,
  }) = _WorkoutSetRequest;
  
  factory WorkoutSetRequest.fromJson(Map<String, Object?> json) => _$WorkoutSetRequestFromJson(json);
}
