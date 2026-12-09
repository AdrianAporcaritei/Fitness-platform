import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'booking_tile.dart';
import 'calendar_dates.dart';

const _maxChips = 3;

/// The 42 days of [grid] for [month]. Wide: chips in each cell. Narrow: a dot
/// per booking, and the selected day's bookings listed below the grid.
class CalendarMonthView extends StatefulWidget {
  const CalendarMonthView({
    super.key,
    required this.month,
    required this.grid,
    required this.byDay,
    required this.today,
    required this.onOpen,
    required this.onShowDay,
    required this.onDayTap,
  });

  final DateTime month;
  final List<DateTime> grid;
  final Map<DateTime, List<CalendarEntry>> byDay;
  final DateTime today;
  final void Function(CalendarEntry) onOpen;
  final void Function(DateTime) onShowDay;
  final void Function(DateTime) onDayTap;

  @override
  State<CalendarMonthView> createState() => _CalendarMonthViewState();
}

class _CalendarMonthViewState extends State<CalendarMonthView> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final weekdays = widget.grid.take(7);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= calendarWideBreakpoint;
        final selected = widget.grid.contains(_selected) ? _selected : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final d in weekdays)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Center(
                        child: Text(
                          wide
                              ? DateFormat.E(locale).format(d)
                              : DateFormat.E(locale).format(d).substring(0, 1),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTokens.textMuted),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var w = 0; w < 6; w++)
              Row(
                children: [
                  for (final day in widget.grid.skip(w * 7).take(7))
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(1),
                        child: _Cell(
                          key: Key('day-${isoDate(day)}'),
                          day: day,
                          inMonth: day.month == widget.month.month,
                          isToday: day == widget.today,
                          entries: widget.byDay[day] ?? const [],
                          wide: wide,
                          selected: day == selected,
                          onOpen: widget.onOpen,
                          onShowDay: widget.onShowDay,
                          onDayTap: widget.onDayTap,
                          onSelect: () => setState(() => _selected = day),
                        ),
                      ),
                    ),
                ],
              ),
            if (!wide && selected != null) ...[
              const SizedBox(height: 16),
              for (final e in widget.byDay[selected] ?? const <CalendarEntry>[])
                BookingTile(
                  entry: e,
                  compact: false,
                  onTap: () => widget.onOpen(e),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.entries,
    required this.wide,
    required this.selected,
    required this.onOpen,
    required this.onShowDay,
    required this.onDayTap,
    required this.onSelect,
  });

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final List<CalendarEntry> entries;
  final bool wide;
  final bool selected;
  final void Function(CalendarEntry) onOpen;
  final void Function(DateTime) onShowDay;
  final void Function(DateTime) onDayTap;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTokens.radiusSmall);
    final number = Text(
      '${day.day}',
      style: theme.bodyMedium?.copyWith(
        color: inMonth ? AppTokens.text : AppTokens.textSubtle,
        fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
      ),
    );
    final Widget content;
    if (wide) {
      final extra = entries.length - _maxChips;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => onShowDay(day),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: number,
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final e in entries.take(_maxChips))
            BookingTile(entry: e, compact: true, onTap: () => onOpen(e)),
          if (extra > 0)
            InkWell(
              onTap: () => onShowDay(day),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  AppLocalizations.of(context).calendarMore(extra),
                  style: theme.bodySmall?.copyWith(color: AppTokens.accent),
                ),
              ),
            ),
        ],
      );
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          number,
          const SizedBox(height: 4),
          SizedBox(
            height: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < entries.length && i < _maxChips; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: const BoxDecoration(
                      color: AppTokens.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    return Material(
      color: isToday || selected ? AppTokens.accentSurface : AppTokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: isToday || selected ? AppTokens.accent : AppTokens.border,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: wide ? () => onDayTap(day) : onSelect,
        child: Container(
          // The wide cell's text (day, 3 chips, "+N more") scales with the text
          // size, so its height does too.
          // 134 fits the 13 px bodySmall "+N more" line at text scale 1.3.
          height: wide
              ? 134 * math.max(1, MediaQuery.textScalerOf(context).scale(1))
              : 52,
          padding: const EdgeInsets.all(4),
          child: content,
        ),
      ),
    );
  }
}
