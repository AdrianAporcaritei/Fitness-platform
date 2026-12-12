import '../coach/workouts/calendar/calendar_dates.dart' as dates;

/// The day the overview shows, and the "today" it never goes past. All dates
/// are date-only; weeks run Monday to Sunday.
class OverviewSelection {
  OverviewSelection({required DateTime today, required DateTime chosen})
    : today = dates.dateOnly(today),
      chosen = dates.dateOnly(chosen);

  final DateTime today;
  final DateTime chosen;

  /// The Monday of the chosen day's week.
  DateTime get weekStart => dates.weekStart(chosen);

  /// False in today's week: there is nothing after today.
  bool get canGoForward => weekStart.isBefore(dates.weekStart(today));

  /// The Sunday of the previous week.
  OverviewSelection previousWeek() =>
      OverviewSelection(today: today, chosen: dates.addDays(weekStart, -1));

  /// Today when the next week is today's week, else that week's Sunday.
  OverviewSelection nextWeek() {
    final nextStart = dates.addDays(weekStart, 7);
    final target = nextStart == dates.weekStart(today)
        ? today
        : dates.addDays(nextStart, 6);
    return OverviewSelection(today: today, chosen: target);
  }

  /// Days after today are ignored.
  OverviewSelection pick(DateTime day) {
    final d = dates.dateOnly(day);
    return d.isAfter(today) ? this : OverviewSelection(today: today, chosen: d);
  }
}
