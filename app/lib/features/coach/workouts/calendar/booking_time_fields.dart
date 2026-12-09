import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import 'calendar_layout.dart';

/// The start time the "Set a time" switch turns on with.
const defaultStartMinute = 18 * 60;

/// "Set a time" switch with, when on, a start-time button (24-hour picker) and
/// a duration dropdown. Self-contained: state lives in the owner. Used by the
/// book dialog and the booking editor's time sheet.
class BookingTimeFields extends StatelessWidget {
  const BookingTimeFields({
    super.key,
    required this.startMinute,
    required this.duration,
    required this.enabled,
    required this.error,
    required this.onStartChanged,
    required this.onDurationChanged,
  });

  /// Minutes since midnight; null when the switch is off.
  final int? startMinute;
  final int duration;
  final bool enabled;

  /// Shown under the controls (e.g. "Ends after midnight.").
  final String? error;
  final ValueChanged<int?> onStartChanged;
  final ValueChanged<int> onDurationChanged;

  Future<void> _pick(BuildContext context) async {
    final initial = startMinute ?? defaultStartMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) onStartChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final start = startMinute;
    final error = this.error;
    final choices = durationChoices.contains(duration)
        ? durationChoices
        : [...durationChoices, duration];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.bookSetTime),
          value: start != null,
          onChanged: enabled
              ? (on) => onStartChanged(on ? defaultStartMinute : null)
              : null,
        ),
        if (start != null)
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.bookStartTime,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              OutlinedButton.icon(
                key: const Key('book-start-time'),
                onPressed: enabled ? () => _pick(context) : null,
                icon: const Icon(Icons.schedule, size: 18),
                label: Text(formatHhMm(start)),
              ),
              Text(
                l.bookDuration,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              DropdownButton<int>(
                key: const Key('book-duration'),
                value: duration,
                onChanged: enabled ? (d) => onDurationChanged(d!) : null,
                items: [
                  for (final n in choices)
                    DropdownMenuItem(
                      value: n,
                      child: Text(l.bookDurationMinutes(n)),
                    ),
                ],
              ),
            ],
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
