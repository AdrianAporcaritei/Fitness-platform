import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/star_rating.dart';
import 'calendar_layout.dart';

/// One booking. [compact] is the chip ("Maria · Legs", "18:00 Maria · Legs"
/// when timed); [blockHeight] is a timed block in the hour grid; otherwise a
/// card with the workout, the client and the status.
class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.entry,
    required this.compact,
    required this.onTap,
    this.blockHeight,
    this.showStatus = false,
  });

  final CalendarEntry entry;
  final bool compact;

  /// Height of the hour-grid block this tile fills; null outside the grid.
  final double? blockHeight;

  /// Compact chip only: prefix the status / Paused icons (the hour grid's
  /// "Any time" strip; month chips stay plain).
  final bool showStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final paused = entry.relationshipStatus == CurrentRelationshipStatus.paused;
    final missed = entry.missed;
    final statusLabel = switch (entry.status) {
      WorkoutStatus.inProgress => l.workoutStatusInProgress,
      WorkoutStatus.completed => l.workoutStatusCompleted,
      WorkoutStatus.skipped => l.workoutStatusSkipped,
      _ when missed => l.workoutStatusMissed,
      _ => null,
    };
    final rating = entry.rating;
    final radius = BorderRadius.circular(AppTokens.radiusSmall);

    final start = parseHhMm(entry.startTime);
    final minutes = entry.durationMinutes;
    final timed = start != null && minutes != null;

    if (blockHeight != null && timed) {
      return _block(
        context,
        range: timeRange(start, minutes),
        height: blockHeight!,
        paused: paused || missed,
      );
    }

    if (compact) {
      final prefix = timed ? '${formatHhMm(start)} ' : '';
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: AppTokens.surface3,
          shape: _shape(radius, missed),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(
                children: [
                  if (showStatus) ..._statusIcons(context, entry),
                  ..._planIcon(context, entry),
                  Expanded(
                    child: Text(
                      '$prefix${entry.clientFirstName} · ${entry.workoutName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.bodySmall?.copyWith(
                        color: paused || missed
                            ? AppTokens.textSubtle
                            : AppTokens.text,
                      ),
                    ),
                  ),
                  if (rating != null) ...[
                    const SizedBox(width: 3),
                    StarRating(value: rating, size: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: missed ? AppTokens.surface3 : AppTokens.surface2,
        shape: _shape(radius, missed, plain: AppTokens.border),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.workoutName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${timed ? '${timeRange(start, minutes)} · ' : ''}'
                  '${entry.clientFirstName} ${entry.clientLastName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodySmall?.copyWith(color: AppTokens.textMuted),
                ),
                if (statusLabel != null || paused || rating != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (statusLabel != null)
                          _Badge(
                            statusLabel,
                            entry.status == WorkoutStatus.completed
                                ? AppTokens.success
                                : AppTokens.accent,
                          ),
                        if (rating != null) StarRating(value: rating, size: 12),
                        if (paused)
                          _Badge(l.calendarPaused, AppTokens.textMuted),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small icons for the booking's status and a paused client, each with a
/// tooltip and a semantics label. A PLANNED booking of an active client has
/// none.
List<Widget> _statusIcons(BuildContext context, CalendarEntry entry) {
  final l = AppLocalizations.of(context);
  final items = <(IconData, String, Color)>[
    switch (entry.status) {
      WorkoutStatus.completed => (
        Icons.check_circle,
        l.workoutStatusCompleted,
        AppTokens.success,
      ),
      WorkoutStatus.inProgress => (
        Icons.play_circle,
        l.workoutStatusInProgress,
        AppTokens.accent,
      ),
      WorkoutStatus.skipped => (
        Icons.skip_next,
        l.workoutStatusSkipped,
        AppTokens.textMuted,
      ),
      _ when entry.missed => (
        Icons.warning_amber_rounded,
        l.workoutStatusMissed,
        AppTokens.accent,
      ),
      _ => (Icons.circle, '', AppTokens.textMuted),
    },
    if (entry.relationshipStatus == CurrentRelationshipStatus.paused)
      (Icons.pause_circle, l.calendarPaused, AppTokens.textMuted),
  ].where((e) => e.$2.isNotEmpty).toList();
  return [
    for (final (icon, label, color) in items)
      Padding(
        padding: const EdgeInsets.only(right: 3),
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: Semantics(
            label: label,
            child: ExcludeSemantics(child: Icon(icon, size: 13, color: color)),
          ),
        ),
      ),
  ];
}

/// The "from a plan" marker (empty for a plain booking), with a tooltip and a
/// semantics label naming the plan.
List<Widget> _planIcon(BuildContext context, CalendarEntry entry) {
  if (entry.planId == null) return const [];
  final label = AppLocalizations.of(context)
      .bookingFromPlan(entry.planName ?? '');
  return [
    Padding(
      padding: const EdgeInsets.only(right: 3),
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          label: label,
          child: const ExcludeSemantics(
            child: Icon(
              Icons.view_week_outlined,
              size: 13,
              color: AppTokens.textMuted,
            ),
          ),
        ),
      ),
    ),
  ];
}

/// A missed tile gets a warning outline; otherwise [plain] (none for chips).
ShapeBorder _shape(BorderRadius radius, bool missed, {Color? plain}) =>
    RoundedRectangleBorder(
      borderRadius: radius,
      side: missed
          ? const BorderSide(color: AppTokens.accent)
          : plain == null
          ? BorderSide.none
          : BorderSide(color: plain),
    );

extension on BookingTile {
  /// A block of the hour grid: time range, workout, client; from 44 px up the
  /// status badges too. Anything that does not fit is clipped.
  Widget _block(
    BuildContext context, {
    required String range,
    required double height,
    required bool paused,
  }) {
    final theme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTokens.radiusSmall);
    final tall = height >= 44;
    final missed = entry.missed;
    final rating = entry.rating;
    final muted = paused ? AppTokens.textSubtle : AppTokens.text;
    final small = theme.bodySmall?.copyWith(fontSize: 11, height: 1.2);
    final Widget content = height < 36
        ? Text.rich(
            TextSpan(
              children: [
                for (final i in [
                  ..._statusIcons(context, entry),
                  ..._planIcon(context, entry),
                ])
                  WidgetSpan(alignment: PlaceholderAlignment.middle, child: i),
                TextSpan(
                  text: range,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: ' ${entry.workoutName}'),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small?.copyWith(color: muted),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ..._statusIcons(context, entry),
                  ..._planIcon(context, entry),
                  Expanded(
                    child: Text(
                      range,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small?.copyWith(
                        color: AppTokens.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                entry.workoutName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: small?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (tall)
                Text(
                  entry.clientFirstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small?.copyWith(color: AppTokens.textMuted),
                ),
              if (tall && rating != null) StarRating(value: rating, size: 11),
            ],
          );
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Material(
        color: AppTokens.surface2,
        shape: _shape(radius, missed, plain: AppTokens.border),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ClipRect(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minHeight: 0,
                maxHeight: double.infinity,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTokens.surface3,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
