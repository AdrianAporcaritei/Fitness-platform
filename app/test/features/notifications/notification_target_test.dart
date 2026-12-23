import 'package:ana_fit_lab/core/api/generated/export.dart'
    hide UnreadNotificationCount;
import 'package:ana_fit_lab/features/notifications/notification_target.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

AppNotification _n(
  String type,
  Map<String, Object?> payload, {
  bool available = true,
}) => AppNotification.fromJson(
  notificationJson(type: type, payload: payload, available: available),
);

void main() {
  const workout = {'workoutId': 'w1', 'workoutName': 'Legs'};
  const plan = {'planId': 'p1', 'planName': 'Base', 'startDate': '2026-10-12'};

  final rows = <String, (String, Map<String, Object?>, String)>{
    'completed workout': (
      'WORKOUT_COMPLETED',
      workout,
      '/coach/workouts/calendar/w1?clientPage=u2',
    ),
    'skipped workout': (
      'WORKOUT_SKIPPED',
      workout,
      '/coach/workouts/calendar/w1?clientPage=u2',
    ),
    'customized recipe': (
      'RECIPE_CUSTOMIZED',
      {'date': '2026-10-09'},
      '/coach/clients/u2/meals?date=2026-10-09',
    ),
    'booked workout': (
      'WORKOUT_ASSIGNED',
      {...workout, 'kind': 'BOOKING', 'date': '2026-10-12'},
      '/workouts/w1',
    ),
    'assigned workout plan': (
      'WORKOUT_ASSIGNED',
      {...plan, 'kind': 'PLAN'},
      '/workouts',
    ),
    'assigned meal plan': (
      'MEAL_PLAN_ASSIGNED',
      plan,
      '/meals?date=2026-10-12',
    ),
    'weekly review': (
      'WEEKLY_REVIEW_POSTED',
      {'reviewId': 'r1', 'weekStart': '2026-10-05'},
      '/reviews',
    ),
    'nutrition day review': (
      'NUTRITION_DAY_REVIEWED',
      {'date': '2026-10-09'},
      '/meals?date=2026-10-09',
    ),
    'assigned task': (
      'TASK_ASSIGNED',
      {'taskId': 't1', 'title': 'Walk'},
      '/tasks',
    ),
    'completed task': (
      'TASK_COMPLETED',
      {'taskId': 't1', 'title': 'Walk'},
      '/coach/clients/u2/tasks',
    ),
  };

  for (final MapEntry(key: name, value: (type, payload, target))
      in rows.entries) {
    test('$name -> $target', () {
      expect(notificationTarget(_n(type, payload)), target);
    });
  }

  test('unavailable gives null', () {
    expect(
      notificationTarget(_n('WORKOUT_COMPLETED', workout, available: false)),
      isNull,
    );
  });

  test('a type or assignment kind from a newer server gives null', () {
    expect(notificationTarget(_n('SOMETHING_NEW', const {})), isNull);
    expect(
      notificationTarget(_n('WORKOUT_ASSIGNED', {'kind': 'OTHER'})),
      isNull,
    );
  });
}
