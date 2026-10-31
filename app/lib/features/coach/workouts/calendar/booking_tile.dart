import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';

/// One booking. [compact] is the month chip ("Maria · Legs"); otherwise a card
/// with the workout, the client and the status.
class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.entry,
    required this.compact,
    required this.onTap,
  });

  final CalendarEntry entry;
  final bool compact;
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

    if (compact) {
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
                '${entry.clientFirstName} · ${entry.workoutName}',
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
