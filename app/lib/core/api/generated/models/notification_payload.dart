// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'notification_assignment_kind.dart';

part 'notification_payload.freezed.dart';
part 'notification_payload.g.dart';

/// What the notification points to; each type fills only its own fields and the others are omitted. WORKOUT_COMPLETED: workoutId, workoutName, stars (if given). WORKOUT_SKIPPED: workoutId, workoutName. RECIPE_CUSTOMIZED and NUTRITION_DAY_REVIEWED: date. WORKOUT_ASSIGNED: kind, then planId, planName, startDate (PLAN) or workoutId, workoutName, date (BOOKING). MEAL_PLAN_ASSIGNED: planId, planName, startDate. WEEKLY_REVIEW_POSTED: reviewId, weekStart. TASK_ASSIGNED: taskId, title, dueDate (if set). TASK_COMPLETED: taskId, title.
///
@Freezed()
abstract class NotificationPayload with _$NotificationPayload {
  const factory NotificationPayload({
    NotificationAssignmentKind? kind,
    String? workoutId,
    String? workoutName,
    int? stars,
    String? planId,
    String? planName,
    DateTime? startDate,
    DateTime? date,
    DateTime? weekStart,
    String? reviewId,
    String? taskId,
    String? title,
    DateTime? dueDate,
  }) = _NotificationPayload;
  
  factory NotificationPayload.fromJson(Map<String, Object?> json) => _$NotificationPayloadFromJson(json);
}
