// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'set_type.dart';

part 'client_workout_set_response.freezed.dart';
part 'client_workout_set_response.g.dart';

@Freezed()
abstract class ClientWorkoutSetResponse with _$ClientWorkoutSetResponse {
  const factory ClientWorkoutSetResponse({
    required String id,
    required int setNumber,
    required SetType setType,
    required int plannedReps,
    required num? plannedWeightKg,
    required num? plannedRpe,
    required bool done,
    required int? actualReps,
    required num? actualWeightKg,
    required num? actualRpe,
    required DateTime? completedAt,
  }) = _ClientWorkoutSetResponse;
  
  factory ClientWorkoutSetResponse.fromJson(Map<String, Object?> json) => _$ClientWorkoutSetResponseFromJson(json);
}
