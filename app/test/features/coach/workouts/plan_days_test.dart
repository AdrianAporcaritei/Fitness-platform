import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/coach/workouts/plans/plan_days.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  test('limits match the backend', () {
    expect(maxWeeks, 52);
    expect(maxPerDay, 5);
  });

  test('week is 1-based, weekday 0 is Monday', () {
    expect(planWeek(0), 1);
    expect(planWeek(6), 1);
    expect(planWeek(7), 2);
    expect(planWeekday(0), 0);
    expect(planWeekday(9), 2);
    expect(planWeekday(13), 6);
  });

  test('day index from week and weekday', () {
    expect(planDayIndex(1, 0), 0);
    expect(planDayIndex(3, 4), 18);
    expect(planWeek(planDayIndex(52, 6)), 52);
  });

  test('label names the week and the weekday', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(planDayLabel(l, 'en', 8), 'Week 2, Tue');
    expect(planDayLabel(l, 'en', 0), 'Week 1, Mon');
    expect(planDayLabel(l, 'en', 13), 'Week 2, Sun');
  });
}
