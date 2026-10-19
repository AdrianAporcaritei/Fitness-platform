// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'goal_type.dart';
import 'goal_unit.dart';

part 'save_goal_request.freezed.dart';
part 'save_goal_request.g.dart';

@Freezed()
abstract class SaveGoalRequest with _$SaveGoalRequest {
  const factory SaveGoalRequest({
    required GoalType type,

    /// Trimmed; blank is stored as null. Required for a CUSTOM goal.
    String? description,
    num? startValue,
    num? targetValue,

    /// startValue, targetValue and unit must be all set or all null.
    GoalUnit? unit,
    DateTime? targetDate,
  }) = _SaveGoalRequest;
  
  factory SaveGoalRequest.fromJson(Map<String, Object?> json) => _$SaveGoalRequestFromJson(json);
}
