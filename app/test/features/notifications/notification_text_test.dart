import 'package:ana_fit_lab/core/api/generated/export.dart'
    hide UnreadNotificationCount;
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/notifications/notification_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/fixtures.dart';

AppNotification _n(String type, Map<String, Object?> payload) =>
    AppNotification.fromJson(notificationJson(type: type, payload: payload));

void main() {
  const en = Locale('en');
  const ro = Locale('ro');
  final l = lookupAppLocalizations(en);
  const plan = {'planId': 'p1', 'planName': 'Base', 'startDate': '2026-10-12'};

  setUpAll(initializeDateFormatting);

  String text(String type, Map<String, Object?> payload) =>
      notificationText(l, en, _n(type, payload));

  test('each type in English', () {
    expect(
      text('WORKOUT_COMPLETED', {'workoutName': 'Legs'}),
      'Ion Pop completed Legs',
    );
    expect(
      text('WORKOUT_COMPLETED', {'workoutName': 'Legs', 'stars': 4}),
      'Ion Pop completed Legs · 4★',
    );
    expect(
      text('WORKOUT_SKIPPED', {'workoutName': 'Legs'}),
      'Ion Pop skipped Legs',
    );
    expect(
      text('RECIPE_CUSTOMIZED', {'date': '2026-10-09'}),
      'Ion Pop changed a recipe in their meals for Fri, Oct 9',
    );
    expect(
      text('WORKOUT_ASSIGNED', {
        'kind': 'BOOKING',
        'workoutName': 'Legs',
        'date': '2026-10-12',
      }),
      'Ion Pop scheduled Legs for Mon, Oct 12',
    );
    expect(
      text('WORKOUT_ASSIGNED', {...plan, 'kind': 'PLAN'}),
      'Ion Pop assigned you the plan Base, starting Mon, Oct 12',
    );
    expect(
      text('MEAL_PLAN_ASSIGNED', plan),
      'Ion Pop assigned you the meal plan Base, starting Mon, Oct 12',
    );
    expect(
      text('WEEKLY_REVIEW_POSTED', {'weekStart': '2026-10-05'}),
      'Ion Pop wrote your review for the week of Mon, Oct 5',
    );
    expect(
      text('NUTRITION_DAY_REVIEWED', {'date': '2026-10-09'}),
      'Ion Pop gave feedback on your meals for Fri, Oct 9',
    );
    expect(
      text('TASK_ASSIGNED', {'taskId': 't1', 'title': 'Walk'}),
      'Ion Pop gave you a task: Walk',
    );
    expect(
      text('TASK_COMPLETED', {'taskId': 't1', 'title': 'Walk'}),
      'Ion Pop completed Walk',
    );
  });

  test('a date in another year than the notification shows the year', () {
    expect(
      text('NUTRITION_DAY_REVIEWED', {'date': '2025-12-31'}),
      'Ion Pop gave feedback on your meals for Wed, Dec 31, 2025',
    );
  });

  test('Romanian', () {
    expect(
      notificationText(
        lookupAppLocalizations(ro),
        ro,
        _n('WORKOUT_SKIPPED', {'workoutName': 'Picioare'}),
      ),
      'Ion Pop a omis Picioare',
    );
    expect(
      notificationText(
        lookupAppLocalizations(ro),
        ro,
        _n('TASK_ASSIGNED', {'title': 'Plimbare'}),
      ),
      'Ion Pop ți-a dat o sarcină: Plimbare',
    );
    expect(
      notificationText(
        lookupAppLocalizations(ro),
        ro,
        _n('TASK_COMPLETED', {'title': 'Plimbare'}),
      ),
      'Ion Pop a finalizat Plimbare',
    );
  });

  test('relativeTimeLabel boundaries', () {
    final now = DateTime(2026, 10, 11, 23, 30);
    String label(Duration age) =>
        relativeTimeLabel(l, en, now.subtract(age), now: now);

    expect(label(const Duration(seconds: 59)), 'Just now');
    expect(label(const Duration(seconds: -30)), 'Just now');
    expect(label(const Duration(minutes: 1)), '1 min ago');
    expect(label(const Duration(minutes: 59)), '59 min ago');
    expect(label(const Duration(minutes: 60)), '1 h ago');
    expect(label(const Duration(hours: 23)), '23 h ago');
    // 23:00 on the previous day, 24 h 30 min ago.
    expect(label(const Duration(hours: 24, minutes: 30)), 'Yesterday');
    expect(label(const Duration(days: 3)), 'Thu, Oct 8');
  });
}
