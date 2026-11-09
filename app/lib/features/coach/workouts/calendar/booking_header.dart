import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'booking_time_fields.dart';
import 'calendar_dates.dart';
import 'calendar_layout.dart';

// The booking-only pieces of the workout editor (see `BookingTarget`).

/// A booking's start (minutes since midnight) and duration in minutes.
typedef BookingTimeValue = ({int start, int duration});

/// [b]'s time, or null when it has none ("Any time").
BookingTimeValue? bookingTime(ScheduledWorkout b) {
  final start = parseHhMm(b.startTime);
  final duration = b.durationMinutes;
  return start == null || duration == null
      ? null
      : (start: start, duration: duration);
}

/// The booking as the library editor's [Workout], for `WorkoutDraft`.
Workout bookingWorkout(ScheduledWorkout b) => Workout(
  id: b.id,
  name: b.name,
  description: b.description,
  exercises: b.exercises,
  createdAt: b.createdAt,
  updatedAt: b.updatedAt,
);

/// The coach cannot change [b]: once the client has started it (it is not
/// `PLANNED` any more) it is theirs, and a paused client's data is read-only.
/// A plan workout is also locked once its plan has ended ([plan] is its plan,
/// when loaded).
bool bookingReadOnly(ScheduledWorkout b, {WorkoutPlan? plan}) =>
    bookingReadOnlyReasonKind(b, plan) != null;

enum BookingLock { paused, planEnded, notPlanned }

BookingLock? bookingReadOnlyReasonKind(ScheduledWorkout b, WorkoutPlan? plan) {
  if (b.status != WorkoutStatus.planned) return BookingLock.notPlanned;
  if (b.relationshipStatus == CurrentRelationshipStatus.paused) {
    return BookingLock.paused;
  }
  if (b.planId != null && plan?.status == WorkoutPlanStatus.ended) {
    return BookingLock.planEnded;
  }
  return null;
}

/// Why [bookingReadOnly] holds for [b], or null when the coach can change it.
String? bookingReadOnlyReason(
  AppLocalizations l,
  ScheduledWorkout b, {
  WorkoutPlan? plan,
}) => switch (bookingReadOnlyReasonKind(b, plan)) {
  BookingLock.paused => l.bookingPausedBanner,
  BookingLock.planEnded => l.planEndedBanner,
  BookingLock.notPlanned => switch (b.status) {
    WorkoutStatus.completed => l.bookingCompletedBanner,
    WorkoutStatus.skipped => l.bookingSkippedBanner,
    _ => l.bookingInProgressBanner,
  },
  null => null,
};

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

/// "Maria Popescu · Wed, Nov 4, 2026 · 18:00–19:00" (or "· Any time"), then
/// [clientTimezoneNote] as "client time (zone)". When [editable] the date and
/// the time are buttons: a date picker and [showBookingTimeSheet].
class BookingHeader extends StatelessWidget {
  const BookingHeader({
    super.key,
    required this.clientName,
    required this.date,
    required this.time,
    required this.editable,
    required this.onDateChanged,
    required this.onTimeChanged,
    this.clientTimezoneNote,
    this.planLabel,
    this.onOpenPlan,
    this.firstDate,
    this.lastDate,
    this.dateError,
  });

  final String clientName;
  final DateTime date;
  final BookingTimeValue? time;
  final bool editable;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<BookingTimeValue?> onTimeChanged;

  /// The client's timezone, when it differs from the coach's. Shown only
  /// when the booking has a time.
  final String? clientTimezoneNote;

  /// "{plan} · Week 2, Wed" of a plan workout; a link to the plan.
  final String? planLabel;
  final VoidCallback? onOpenPlan;

  /// Limits of the date picker (a plan workout's plan); null = the default.
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// The server's complaint about the date, shown under the header.
  final String? dateError;

  Future<void> _pick(BuildContext context) async {
    final first = firstDate ?? pickerFirstDate;
    final last = lastDate ?? pickerLastDate;
    final initial = date.isBefore(first)
        ? first
        : date.isAfter(last)
        ? last
        : date;
    final picked = await showDatePicker(
      context: context,
      initialDate: clampPickerDate(initial),
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onDateChanged(dateOnly(picked));
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showBookingTimeSheet(context, initial: time);
    if (picked != time) onTimeChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = bookingDateLabel(context, date);
    final time = this.time;
    final timeLabel = time == null
        ? l.calendarAnyTime
        : timeRange(time.start, time.duration);
    final note = clientTimezoneNote;
    const muted = TextStyle(color: AppTokens.textMuted);
    final planLabel = this.planLabel;
    final error = dateError;
    final wrap = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (planLabel != null) ...[
          Tooltip(
            message: planLabel,
            child: TextButton.icon(
              key: const Key('booking-plan-link'),
              onPressed: onOpenPlan,
              icon: const Icon(Icons.view_week_outlined, size: 18),
              label: Text(planLabel),
            ),
          ),
          const Text(' · ', style: muted),
        ],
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
        const Text(' · ', style: muted),
        if (editable)
          Tooltip(
            message: l.bookingTimeLabel,
            child: TextButton.icon(
              onPressed: () => _pickTime(context),
              icon: const Icon(Icons.schedule, size: 18),
              label: Text(timeLabel),
            ),
          )
        else
          Text(timeLabel, style: muted),
        if (note != null && time != null) ...[
          const SizedBox(width: 6),
          Text(l.bookingClientTime(note), style: muted),
        ],
      ],
    );
    if (error == null) return wrap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        wrap,
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            error,
            key: const Key('booking-date-error'),
            style: const TextStyle(color: AppTokens.errorText, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

/// Bottom sheet to set, change or remove a booking's time: the book dialog's
/// switch, start time and duration, with the same end-by-midnight rule.
/// Returns the chosen time, null for "no time", or [initial] when dismissed.
Future<BookingTimeValue?> showBookingTimeSheet(
  BuildContext context, {
  BookingTimeValue? initial,
}) async {
  final result = await showModalBottomSheet<({BookingTimeValue? time})>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _BookingTimeSheet(initial: initial),
  );
  return result == null ? initial : result.time;
}

class _BookingTimeSheet extends StatefulWidget {
  const _BookingTimeSheet({required this.initial});

  final BookingTimeValue? initial;

  @override
  State<_BookingTimeSheet> createState() => _BookingTimeSheetState();
}

class _BookingTimeSheetState extends State<_BookingTimeSheet> {
  int? _start;
  var _duration = defaultDurationMinutes;

  @override
  void initState() {
    super.initState();
    _start = widget.initial?.start;
    _duration = widget.initial?.duration ?? defaultDurationMinutes;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final start = _start;
    final fitsDay = start == null || endsByMidnight(start, _duration);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.bookingTimeLabel,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            BookingTimeFields(
              startMinute: start,
              duration: _duration,
              enabled: true,
              error: fitsDay ? null : l.bookEndsAfterMidnight,
              onStartChanged: (m) => setState(() => _start = m),
              onDurationChanged: (d) => setState(() => _duration = d),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(material.cancelButtonLabel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('booking-time-done'),
                  onPressed: fitsDay
                      ? () => Navigator.of(context).pop((
                          time: start == null
                              ? null
                              : (start: start, duration: _duration),
                        ))
                      : null,
                  child: Text(material.okButtonLabel),
                ),
              ],
            ),
          ],
        ),
      ),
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
