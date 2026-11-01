import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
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
  });

  final CalendarEntry entry;
  final bool compact;

  /// Height of the hour-grid block this tile fills; null outside the grid.
  final double? blockHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final paused = entry.relationshipStatus == CurrentRelationshipStatus.paused;
    final statusLabel = switch (entry.status) {
      WorkoutStatus.inProgress => l.workoutStatusInProgress,
      WorkoutStatus.completed => l.workoutStatusCompleted,
      WorkoutStatus.skipped => l.workoutStatusSkipped,
      _ => null,
    };
    final radius = BorderRadius.circular(AppTokens.radiusSmall);

    final start = parseHhMm(entry.startTime);
    final minutes = entry.durationMinutes;
    final timed = start != null && minutes != null;

    if (blockHeight != null && timed) {
      return _block(
        context,
        range: timeRange(start, minutes),
        height: blockHeight!,
        paused: paused,
        statusLabel: statusLabel,
      );
    }

    if (compact) {
      final prefix = timed ? '${formatHhMm(start)} ' : '';
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: AppTokens.surface3,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Text(
                '$prefix${entry.clientFirstName} · ${entry.workoutName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.bodySmall?.copyWith(
                  color: paused ? AppTokens.textSubtle : AppTokens.text,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: AppTokens.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppTokens.border),
        ),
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
                  '${entry.clientFirstName} ${entry.clientLastName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodySmall?.copyWith(color: AppTokens.textMuted),
                ),
                if (statusLabel != null || paused)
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

extension on BookingTile {
  /// A block of the hour grid: time range, workout, client; from 44 px up the
  /// status badges too. Anything that does not fit is clipped.
  Widget _block(
    BuildContext context, {
    required String range,
    required double height,
    required bool paused,
    required String? statusLabel,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppTokens.radiusSmall);
    final tall = height >= 44;
    final muted = paused ? AppTokens.textSubtle : AppTokens.text;
    final small = theme.bodySmall?.copyWith(fontSize: 11, height: 1.2);
    final Widget content = height < 36
        ? Text.rich(
            TextSpan(
              children: [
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
              Text(
                range,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: small?.copyWith(
                  color: AppTokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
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
              if (tall && (statusLabel != null || paused))
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      if (statusLabel != null)
                        _Badge(
                          statusLabel,
                          entry.status == WorkoutStatus.completed
                              ? AppTokens.success
                              : AppTokens.accent,
                        ),
                      if (paused) _Badge(l.calendarPaused, AppTokens.textMuted),
                    ],
                  ),
                ),
            ],
          );
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Material(
        color: AppTokens.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppTokens.border),
        ),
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
