// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'goal_status.dart';

part 'close_goal_request.freezed.dart';
part 'close_goal_request.g.dart';

@Freezed()
abstract class CloseGoalRequest with _$CloseGoalRequest {
  const factory CloseGoalRequest({
    required GoalStatus status,
  }) = _CloseGoalRequest;
  
  factory CloseGoalRequest.fromJson(Map<String, Object?> json) => _$CloseGoalRequestFromJson(json);
}
