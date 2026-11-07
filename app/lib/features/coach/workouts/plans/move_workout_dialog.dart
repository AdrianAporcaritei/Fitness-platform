import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import 'plan_days.dart';

/// Asks for a new day of a plan workout: a week (1…[weeks]) and a weekday,
/// starting on its current [dayIndex]. Returns the chosen day index, or null
/// when cancelled.
Future<int?> showMoveWorkoutDialog(
  BuildContext context, {
  required int weeks,
  required int dayIndex,
}) => showDialog<int>(
  context: context,
  builder: (_) => MoveWorkoutDialog(weeks: weeks, dayIndex: dayIndex),
);

class MoveWorkoutDialog extends StatefulWidget {
  const MoveWorkoutDialog({
    super.key,
    required this.weeks,
    required this.dayIndex,
  });

  final int weeks;
  final int dayIndex;

  @override
  State<MoveWorkoutDialog> createState() => _MoveWorkoutDialogState();
}

class _MoveWorkoutDialogState extends State<MoveWorkoutDialog> {
  late var _week = planWeek(widget.dayIndex);
  late var _weekday = planWeekday(widget.dayIndex);

  int get _target => planDayIndex(_week, _weekday);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final changed = _target != widget.dayIndex;
    return AlertDialog(
      key: const Key('move-dialog'),
      title: Text(l.planMoveTo),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<int>(
              value: _week,
              items: [
                for (var w = 1; w <= widget.weeks; w++)
                  DropdownMenuItem(value: w, child: Text(l.planWeekTitle(w))),
              ],
              onChanged: (w) {
                if (w != null) setState(() => _week = w);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 0; d < 7; d++)
                  ChoiceChip(
                    label: Text(planWeekdayName(locale, d)),
                    selected: _weekday == d,
                    onSelected: (_) => setState(() => _weekday = d),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: changed ? () => Navigator.of(context).pop(_target) : null,
          child: Text(l.planMove),
        ),
      ],
    );
  }
}
