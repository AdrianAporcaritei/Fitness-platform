// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum NotificationType {
  @JsonValue('WORKOUT_COMPLETED')
  workoutCompleted('WORKOUT_COMPLETED'),
  @JsonValue('WORKOUT_SKIPPED')
  workoutSkipped('WORKOUT_SKIPPED'),
  @JsonValue('RECIPE_CUSTOMIZED')
  recipeCustomized('RECIPE_CUSTOMIZED'),
  @JsonValue('WORKOUT_ASSIGNED')
  workoutAssigned('WORKOUT_ASSIGNED'),
  @JsonValue('MEAL_PLAN_ASSIGNED')
  mealPlanAssigned('MEAL_PLAN_ASSIGNED'),
  @JsonValue('WEEKLY_REVIEW_POSTED')
  weeklyReviewPosted('WEEKLY_REVIEW_POSTED'),
  @JsonValue('NUTRITION_DAY_REVIEWED')
  nutritionDayReviewed('NUTRITION_DAY_REVIEWED'),
  @JsonValue('TASK_ASSIGNED')
  taskAssigned('TASK_ASSIGNED'),
  @JsonValue('TASK_COMPLETED')
  taskCompleted('TASK_COMPLETED'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const NotificationType(this.json);

  factory NotificationType.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;
  String toJson() {
    final value = json;
    if (value == null) {
      throw StateError('Cannot convert enum value with null JSON representation to String. '
          'This usually happens for \$unknown or @JsonValue(null) entries.');
    }
    return value as String;
  }

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<NotificationType> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
