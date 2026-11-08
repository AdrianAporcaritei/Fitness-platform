// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'finish_workout_request.freezed.dart';
part 'finish_workout_request.g.dart';

@Freezed()
abstract class FinishWorkoutRequest with _$FinishWorkoutRequest {
  const factory FinishWorkoutRequest({
    int? perceivedExertion,
    int? rating,
    String? comment,
  }) = _FinishWorkoutRequest;
  
  factory FinishWorkoutRequest.fromJson(Map<String, Object?> json) => _$FinishWorkoutRequestFromJson(json);
}
