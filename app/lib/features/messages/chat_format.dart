import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';

/// The local calendar day of [moment].
DateTime localDay(DateTime moment) {
  final local = moment.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// The separator above a day's messages: "Today", "Yesterday", else the
/// localized date (with the year only when it is not [now]'s year).
String dayLabel(DateTime moment, Locale locale, {required DateTime now}) {
  final l = lookupAppLocalizations(locale);
  final day = localDay(moment);
  final today = localDay(now);
  if (day == today) return l.chatToday;
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return l.chatYesterday;
  }
  final tag = locale.toString();
  return day.year == today.year
      ? DateFormat.MMMEd(tag).format(day)
      : DateFormat.yMMMEd(tag).format(day);
}

/// The local time of [moment], e.g. "10:05 AM" (en) or "10:05" (ro).
String timeLabel(DateTime moment, Locale locale) =>
    DateFormat.jm(locale.toString()).format(moment.toLocal());
