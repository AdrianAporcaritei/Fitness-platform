// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'goal_status.dart';
import 'goal_type.dart';
import 'goal_unit.dart';

part 'goal.freezed.dart';
part 'goal.g.dart';

@Freezed()
abstract class Goal with _$Goal {
  const factory Goal({
    required String id,
    required GoalType type,
    required String? description,
    required num? startValue,
    required num? targetValue,
    required GoalUnit? unit,
    required DateTime? targetDate,
    required GoalStatus status,
    required Author? setBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime? closedAt,

    /// The caller is the author, has write access and the goal is ACTIVE.
    required bool canEdit,

    /// The caller has write access and the goal is ACTIVE.
    required bool canChangeStatus,
  }) = _Goal;
  
  factory Goal.fromJson(Map<String, Object?> json) => _$GoalFromJson(json);
}
