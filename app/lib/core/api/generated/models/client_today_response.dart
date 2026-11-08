// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_summary.dart';

part 'client_today_response.freezed.dart';
part 'client_today_response.g.dart';

@Freezed()
abstract class ClientTodayResponse with _$ClientTodayResponse {
  const factory ClientTodayResponse({
    required ClientWorkoutSummary? inProgress,
    required List<ClientWorkoutSummary> today,
    required List<ClientWorkoutSummary> missed,

    /// True while the relationship with the coach is ACTIVE; drives the home banner.
    required bool canAct,
  }) = _ClientTodayResponse;
  
  factory ClientTodayResponse.fromJson(Map<String, Object?> json) => _$ClientTodayResponseFromJson(json);
}
