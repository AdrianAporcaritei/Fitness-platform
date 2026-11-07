import 'package:flutter/material.dart';

import '../calendar/calendar_dates.dart';

/// A date picker that offers Mondays only; null when dismissed.
Future<DateTime?> pickMonday(
  BuildContext context, {
  required DateTime initial,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: clampPickerDate(initial),
    firstDate: pickerFirstDate,
    lastDate: pickerLastDate,
    selectableDayPredicate: (d) => d.weekday == DateTime.monday,
  );
  return picked == null ? null : dateOnly(picked);
}
