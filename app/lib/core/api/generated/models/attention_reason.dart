// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attention_reason_type.dart';

part 'attention_reason.freezed.dart';
part 'attention_reason.g.dart';

@Freezed()
abstract class AttentionReason with _$AttentionReason {
  const factory AttentionReason({
    required AttentionReasonType type,

    /// MISSED_WORKOUTS the number of missed workouts; NO_FOOD_LOGGED the days without food (3); OFF_TARGET the on-target days. Null otherwise.
    required int? count,

    /// OFF_TARGET only, the days counted. Null otherwise.
    required int? ofDays,

    /// MISSED_WORKOUTS the earliest missed date; NO_FOOD_LOGGED the last day with food logged in the last 14 days (null when none); INVITATION_EXPIRED the expiry date (UTC). Null otherwise.
    required DateTime? since,
  }) = _AttentionReason;
  
  factory AttentionReason.fromJson(Map<String, Object?> json) => _$AttentionReasonFromJson(json);
}
