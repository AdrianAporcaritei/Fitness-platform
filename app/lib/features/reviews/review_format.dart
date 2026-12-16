import 'package:intl/intl.dart';

/// "7–13 Dec", "29 Dec – 4 Jan" across months, "29 Dec 2025 – 4 Jan 2026"
/// across years, for the week starting [weekStart] (a Monday).
String weekLabel(DateTime weekStart, String locale) {
  final first = DateTime(weekStart.year, weekStart.month, weekStart.day);
  final last = DateTime(first.year, first.month, first.day + 6);
  final month = DateFormat('MMM', locale);
  if (first.year != last.year) {
    return '${first.day} ${month.format(first)} ${first.year} – '
        '${last.day} ${month.format(last)} ${last.year}';
  }
  if (first.month != last.month) {
    return '${first.day} ${month.format(first)} – '
        '${last.day} ${month.format(last)}';
  }
  return '${first.day}–${last.day} ${month.format(last)}';
}
