import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart' hide UnreadNotificationCount;
import '../../core/l10n/app_localizations.dart';
import '../messages/chat_format.dart';

/// The sentence shown for [n], with the other person's name.
String notificationText(AppLocalizations l, Locale locale, AppNotification n) {
  final p = n.payload;
  final name = '${n.relatedUser.firstName} ${n.relatedUser.lastName}';
  final workout = p.workoutName ?? '';
  final plan = p.planName ?? '';
  final title = p.title ?? '';

  // Like a chat day separator, with the year only when it is not the one the
  // notification was made in. The payload's dates are calendar days.
  String date(DateTime? day) {
    if (day == null) return '';
    final tag = locale.toString();
    return day.year == n.createdAt.toLocal().year
        ? DateFormat.MMMEd(tag).format(day)
        : DateFormat.yMMMEd(tag).format(day);
  }

  return switch (n.type) {
    NotificationType.workoutCompleted => switch (p.stars) {
      null => l.notificationWorkoutCompleted(name, workout),
      final stars => l.notificationWorkoutCompletedStars(name, workout, stars),
    },
    NotificationType.workoutSkipped => l.notificationWorkoutSkipped(
      name,
      workout,
    ),
    NotificationType.recipeCustomized => l.notificationRecipeCustomized(
      name,
      date(p.date),
    ),
    NotificationType.workoutAssigned =>
      p.kind == NotificationAssignmentKind.plan
          ? l.notificationWorkoutPlanAssigned(name, plan, date(p.startDate))
          : l.notificationWorkoutBooked(name, workout, date(p.date)),
    NotificationType.mealPlanAssigned => l.notificationMealPlanAssigned(
      name,
      plan,
      date(p.startDate),
    ),
    NotificationType.weeklyReviewPosted => l.notificationWeeklyReviewPosted(
      name,
      date(p.weekStart),
    ),
    NotificationType.nutritionDayReviewed => l.notificationNutritionDayReviewed(
      name,
      date(p.date),
    ),
    NotificationType.taskAssigned => l.notificationTaskAssigned(name, title),
    NotificationType.taskCompleted => l.notificationTaskCompleted(name, title),
    // A type from a newer server.
    NotificationType.$unknown => l.notificationsTitle,
  };
}

/// How long ago [moment] was: minutes or hours within a day, then the day.
String relativeTimeLabel(
  AppLocalizations l,
  Locale locale,
  DateTime moment, {
  required DateTime now,
}) {
  final age = now.difference(moment);
  if (age.inMinutes < 1) return l.timeJustNow;
  if (age.inHours < 1) return l.timeMinutesAgo(age.inMinutes);
  if (age.inDays < 1) return l.timeHoursAgo(age.inHours);
  // "Yesterday" or the date.
  return dayLabel(moment, locale, now: now);
}
