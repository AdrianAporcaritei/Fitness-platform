import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';

// Day helpers matching the backend's PlanDays: a plan workout sits on a
// zero-based `dayIndex` = (week - 1) * 7 + weekday, weekday 0 being Monday.

/// The most weeks a plan can have.
const maxWeeks = 52;

/// The most workouts on one day of a plan.
const maxPerDay = 5;

/// The 1-based week of [dayIndex].
int planWeek(int dayIndex) => dayIndex ~/ 7 + 1;

/// The weekday of [dayIndex], 0 = Monday.
int planWeekday(int dayIndex) => dayIndex % 7;

/// The day index of [weekday] (0 = Monday) in the 1-based [week].
int planDayIndex(int week, int weekday) => (week - 1) * 7 + weekday;

/// The short weekday name in [locale], e.g. "Tue" for 1.
String planWeekdayName(String locale, int weekday) =>
    // 2024-01-01 was a Monday; built from y/m/d so no time shift applies.
    DateFormat.E(locale).format(DateTime(2024, 1, 1 + weekday));

/// "Week 2, Tue".
String planDayLabel(AppLocalizations l, String locale, int dayIndex) =>
    l.planWeekDayLabel(
      planWeek(dayIndex),
      planWeekdayName(locale, planWeekday(dayIndex)),
    );
