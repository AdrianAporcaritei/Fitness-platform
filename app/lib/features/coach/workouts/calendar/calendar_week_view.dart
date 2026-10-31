import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/theme/tokens.dart';
import 'booking_tile.dart';
import 'calendar_dates.dart';

/// Width from which the week is seven columns instead of a list of days.
const calendarWideBreakpoint = 700.0;

/// The seven [days] with their bookings: columns when wide, a list of days
/// when narrow (a day without bookings is one line).
class CalendarWeekView extends StatelessWidget {
  const CalendarWeekView({
    super.key,
    required this.days,
    required this.byDay,
    required this.today,
    required this.onOpen,
    required this.onDayTap,
  });

  final List<DateTime> days;
  final Map<DateTime, List<CalendarEntry>> byDay;
  final DateTime today;
  final void Function(CalendarEntry) onOpen;
  final void Function(DateTime) onDayTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= calendarWideBreakpoint;
        final children = [
          for (final day in days)
            _DayBox(
              key: Key('day-${isoDate(day)}'),
              day: day,
              entries: byDay[day] ?? const [],
              isToday: day == today,
              wide: wide,
              locale: locale,
              onOpen: onOpen,
              onTap: () => onDayTap(day),
            ),
        ];
        if (!wide) {
          return Column(
            children: [
              for (final c in children)
                Padding(padding: const EdgeInsets.only(bottom: 6), child: c),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final c in children)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: c,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DayBox extends StatelessWidget {
  const _DayBox({
    super.key,
    required this.day,
    required this.entries,
    required this.isToday,
    required this.wide,
    required this.locale,
    required this.onOpen,
    required this.onTap,
  });

  final DateTime day;
  final List<CalendarEntry> entries;
  final bool isToday;
  final bool wide;
  final String locale;
  final void Function(CalendarEntry) onOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final weekday = DateFormat.E(locale).format(day);
    final header = wide
        ? Column(
            children: [
              Text(
                weekday,
                style: theme.bodySmall?.copyWith(color: AppTokens.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: theme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isToday ? AppTokens.accent : AppTokens.text,
                ),
              ),
            ],
          )
        : Text(
            '$weekday ${DateFormat.MMMd(locale).format(day)}',
            style: theme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isToday ? AppTokens.accent : AppTokens.text,
            ),
          );
    final tiles = [
      for (final e in entries)
        BookingTile(entry: e, compact: false, onTap: () => onOpen(e)),
    ];
    return Material(
      color: isToday ? AppTokens.accentSurface : AppTokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        side: BorderSide(color: isToday ? AppTokens.accent : AppTokens.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: wide ? 260 : 0),
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: wide
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [
              wide ? Center(child: header) : header,
              if (tiles.isNotEmpty) const SizedBox(height: 8),
              ...tiles,
            ],
          ),
        ),
      ),
    );
  }
}
