import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'calendar_dates.dart';

// The booking-only pieces of the workout editor (see `BookingTarget`).

/// The booking as the library editor's [Workout], for `WorkoutDraft`.
Workout bookingWorkout(ScheduledWorkout b) => Workout(
  id: b.id,
  name: b.name,
  description: b.description,
  exercises: b.exercises,
  createdAt: b.createdAt,
  updatedAt: b.updatedAt,
);

/// The coach cannot change [b]: a completed workout never changes, a paused
/// client's data is read-only.
bool bookingReadOnly(ScheduledWorkout b) =>
    b.status == WorkoutStatus.completed ||
    b.relationshipStatus == CurrentRelationshipStatus.paused;

/// Why [bookingReadOnly] holds for [b], or null when the coach can change it.
String? bookingReadOnlyReason(AppLocalizations l, ScheduledWorkout b) =>
    b.status == WorkoutStatus.completed
    ? l.bookingCompletedBanner
    : b.relationshipStatus == CurrentRelationshipStatus.paused
    ? l.bookingPausedBanner
    : null;

/// "Wed, Nov 4, 2026" in the UI language.
String bookingDateLabel(BuildContext context, DateTime date) =>
    DateFormat.yMMMEd(Localizations.localeOf(context).toString()).format(date);

/// Top of the booking editor: back to the calendar, title, and (when
/// [editable]) Delete booking and Save. A null callback disables its button.
class BookingEditorBar extends StatelessWidget {
  const BookingEditorBar({
    super.key,
    required this.title,
    required this.narrow,
    required this.editable,
    required this.onBack,
    required this.onDelete,
    required this.onSave,
  });

  final String title;

  /// Icon-only Delete booking.
  final bool narrow;
  final bool editable;
  final VoidCallback onBack;
  final VoidCallback? onDelete;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: l.bookingBackToCalendar,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (editable) ...[
          if (narrow)
            IconButton(
              tooltip: l.bookingDelete,
              onPressed: onDelete,
              color: AppTokens.errorText,
              icon: const Icon(Icons.delete_outline),
            )
          else
            TextButton.icon(
              onPressed: onDelete,
              style: TextButton.styleFrom(foregroundColor: AppTokens.errorText),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l.bookingDelete),
            ),
          const SizedBox(width: 8),
          FilledButton(onPressed: onSave, child: Text(l.workoutSave)),
        ],
      ],
    );
  }
}

/// "Maria Popescu · Wed, Nov 4, 2026"; when [editable] the date is a button
/// that opens a date picker.
class BookingHeader extends StatelessWidget {
  const BookingHeader({
    super.key,
    required this.clientName,
    required this.date,
    required this.editable,
    required this.onDateChanged,
  });

  final String clientName;
  final DateTime date;
  final bool editable;
  final ValueChanged<DateTime> onDateChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: clampPickerDate(date),
      firstDate: pickerFirstDate,
      lastDate: pickerLastDate,
    );
    if (picked != null) onDateChanged(dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = bookingDateLabel(context, date);
    const muted = TextStyle(color: AppTokens.textMuted);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Icon(Icons.person_outline, size: 18, color: AppTokens.textMuted),
        const SizedBox(width: 6),
        Text(clientName, style: const TextStyle(fontWeight: FontWeight.w500)),
        const Text(' · ', style: muted),
        if (editable)
          Tooltip(
            message: l.bookingChangeDate,
            child: TextButton.icon(
              onPressed: () => _pick(context),
              icon: const Icon(Icons.event, size: 18),
              label: Text(label),
            ),
          )
        else
          Text(label, style: muted),
      ],
    );
  }
}

/// Why the booking is read-only, above the form.
class BookingReadOnlyBanner extends StatelessWidget {
  const BookingReadOnlyBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppTokens.surface2,
      border: Border.all(color: AppTokens.border),
      borderRadius: BorderRadius.circular(AppTokens.radius),
    ),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, size: 18, color: AppTokens.textMuted),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ],
    ),
  );
}
