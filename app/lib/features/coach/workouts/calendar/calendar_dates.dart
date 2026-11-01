import '../../../../core/api/generated/export.dart';

// Date helpers for the calendar. All dates are local calendar days at
// midnight, built from year/month/day so daylight-saving changes never shift
// them (never add a `Duration`).

/// Width from which the week is seven columns instead of one day.
const calendarWideBreakpoint = 700.0;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// The Monday of the week containing [d].
DateTime weekStart(DateTime d) => addDays(d, -(d.weekday - DateTime.monday));

/// The seven days (Monday to Sunday) of the week containing [d].
List<DateTime> weekDays(DateTime d) {
  final start = weekStart(d);
  return [for (var i = 0; i < 7; i++) addDays(start, i)];
}

/// Six weeks starting on the Monday of the week containing the 1st of [d]'s
/// month: 42 days.
List<DateTime> monthGrid(DateTime d) {
  final start = weekStart(DateTime(d.year, d.month, 1));
  return [for (var i = 0; i < 42; i++) addDays(start, i)];
}

/// `YYYY-MM-DD`.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Parses `YYYY-MM-DD`; null when malformed or not a real date.
DateTime? parseIsoDate(String s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime(y, mo, d);
  return date.year == y && date.month == mo && date.day == d ? date : null;
}

/// Entries by calendar day (keys are [dateOnly]); the order within a day is
/// the server's.
Map<DateTime, List<CalendarEntry>> groupByDay(List<CalendarEntry> entries) {
  final byDay = <DateTime, List<CalendarEntry>>{};
  for (final e in entries) {
    byDay.putIfAbsent(dateOnly(e.date), () => []).add(e);
  }
  return byDay;
}

/// Bounds of the booking date pickers.
final pickerFirstDate = DateTime(2000);
final pickerLastDate = DateTime(2100);

/// [d] limited to the picker bounds (showDatePicker asserts on a date outside).
DateTime clampPickerDate(DateTime d) => d.isBefore(pickerFirstDate)
    ? pickerFirstDate
    : d.isAfter(pickerLastDate)
    ? pickerLastDate
    : d;
