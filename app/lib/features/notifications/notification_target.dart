import '../../core/api/generated/export.dart' hide UnreadNotificationCount;
import '../../core/routing/router.dart';

/// Where a tap on [n] leads; null when there is nothing to open: the item is
/// no longer available, or the type is one this build does not know.
String? notificationTarget(AppNotification n) {
  if (!n.available) return null;
  final p = n.payload;
  final other = n.relatedUser.id;
  return switch (n.type) {
    NotificationType.workoutCompleted || NotificationType.workoutSkipped =>
      _with(p.workoutId, (id) => Routes.coachBooking(id, clientId: other)),
    NotificationType.recipeCustomized => Routes.coachClientMeals(
      other,
      date: p.date,
    ),
    NotificationType.workoutAssigned => switch (p.kind) {
      NotificationAssignmentKind.booking => _with(p.workoutId, Routes.workout),
      NotificationAssignmentKind.plan => Routes.workouts,
      _ => null,
    },
    NotificationType.mealPlanAssigned => _with(p.startDate, Routes.mealsOn),
    NotificationType.weeklyReviewPosted => Routes.reviews,
    NotificationType.nutritionDayReviewed => _with(p.date, Routes.mealsOn),
    NotificationType.taskAssigned => Routes.tasks,
    NotificationType.taskCompleted => Routes.coachClientTasks(other),
    NotificationType.$unknown => null,
  };
}

String? _with<T>(T? value, String Function(T) target) =>
    value == null ? null : target(value);
