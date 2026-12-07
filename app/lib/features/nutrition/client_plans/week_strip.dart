import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';

/// Monday to Sunday of one week. A dot marks the days in [plannedDates] (in
/// the accent colour) and in [dots] (in their own colour, which wins); the
/// arrows move to the previous or next week ([onWeekChanged] gets its Monday)
/// and the calendar icon picks any date ([onDateChanged]).
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.weekStart,
    required this.selected,
    required this.today,
    required this.plannedDates,
    this.dots = const {},
    required this.onDateChanged,
    required this.onWeekChanged,
  });

  final DateTime weekStart;
  final DateTime? selected;
  final DateTime today;
  final Set<DateTime> plannedDates;
  final Map<DateTime, Color> dots;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<DateTime> onWeekChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: clampPickerDate(selected ?? today),
      firstDate: pickerFirstDate,
      lastDate: pickerLastDate,
    );
    if (picked != null) onDateChanged(dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final month = DateFormat.yMMMM(locale).format(addDays(weekStart, 3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                toBeginningOfSentenceCase(month, locale),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: l.mealWeekPrevious,
              onPressed: () => onWeekChanged(addDays(weekStart, -7)),
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l.mealWeekNext,
              onPressed: () => onWeekChanged(addDays(weekStart, 7)),
              icon: const Icon(Icons.chevron_right),
            ),
            IconButton(
              tooltip: l.mealWeekPickDate,
              onPressed: () => _pick(context),
              icon: const Icon(Icons.calendar_month_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(child: _dayCell(context, locale, addDays(weekStart, i))),
          ],
        ),
      ],
    );
  }

  Widget _dayCell(BuildContext context, String locale, DateTime day) {
    final iso = isoDate(day);
    final isToday = day == today;
    final isSelected = day == selected;
    final dotColor =
        dots[day] ?? (plannedDates.contains(day) ? AppTokens.accent : null);
    return InkWell(
      key: Key('week-day-$iso'),
      borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      onTap: () => onDateChanged(day),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _shortName(locale, day),
              style: const TextStyle(
                color: AppTokens.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              key: isSelected
                  ? Key('week-selected-$iso')
                  : isToday
                  ? Key('week-today-$iso')
                  : null,
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppTokens.accent : null,
                border: Border.all(
                  color: isToday || isSelected
                      ? AppTokens.accent
                      : AppTokens.borderStrong,
                  width: 2,
                ),
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTokens.onAccent : AppTokens.text,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 6,
              child: dotColor != null
                  ? DecoratedBox(
                      key: Key('week-dot-$iso'),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                      ),
                      child: const SizedBox(width: 6, height: 6),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mon" / "Lun": the locale's short weekday without a trailing dot.
String _shortName(String locale, DateTime day) {
  final name = DateFormat.E(locale).format(day).replaceAll('.', '');
  return toBeginningOfSentenceCase(name, locale);
}
