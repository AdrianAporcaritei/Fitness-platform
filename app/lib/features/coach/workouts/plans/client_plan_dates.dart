import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../calendar/calendar_dates.dart';

// Date rules of client plans. All dates are local calendar days (see
// calendar_dates.dart).

/// The first Monday on or after [today].
DateTime nextMonday(DateTime today) {
  final d = dateOnly(today);
  return addDays(d, (DateTime.monday - d.weekday + 7) % 7);
}

/// The last day (a Sunday) of a plan of [weeks] weeks starting on [start].
DateTime planEndDate(DateTime start, int weeks) =>
    addDays(dateOnly(start), weeks * 7 - 1);

enum PlanPhase { upcoming, current, finished, ended }

/// Where a client plan stands on [today]; [ended] wins over the dates.
PlanPhase planPhase({
  required DateTime start,
  required int weeks,
  required bool ended,
  required DateTime today,
}) {
  if (ended) return PlanPhase.ended;
  final t = dateOnly(today);
  if (t.isBefore(dateOnly(start))) return PlanPhase.upcoming;
  if (t.isAfter(planEndDate(start, weeks))) return PlanPhase.finished;
  return PlanPhase.current;
}

/// First and last day of 1-based [week] of a plan starting on [start].
(DateTime, DateTime) weekDates(DateTime start, int week) {
  final first = addDays(dateOnly(start), (week - 1) * 7);
  return (first, addDays(first, 6));
}

/// The ACTIVE plans of [plans] whose date range intersects the range of a plan
/// of [weeks] weeks starting on [start] (both ends inclusive).
List<WorkoutPlanSummary> overlappingPlans(
  List<WorkoutPlanSummary> plans,
  DateTime start,
  int weeks,
) {
  final s = dateOnly(start);
  final e = planEndDate(s, weeks);
  return [
    for (final p in plans)
      if (p.status == WorkoutPlanStatus.active &&
          p.startDate != null &&
          !dateOnly(p.startDate!).isAfter(e) &&
          !planEndDate(p.startDate!, p.weeks).isBefore(s))
        p,
  ];
}

/// "23–29 Nov", or "30 Nov – 6 Dec" when the range crosses a month.
String dayRangeLabel(String locale, DateTime first, DateTime last) {
  final month = DateFormat('MMM', locale);
  if (first.month == last.month && first.year == last.year) {
    return '${first.day}–${last.day} ${month.format(last)}';
  }
  return '${first.day} ${month.format(first)} – '
      '${last.day} ${month.format(last)}';
}
