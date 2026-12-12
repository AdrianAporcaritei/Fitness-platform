import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/status_badge.dart';

/// A workout in the client's lists: name, date or time, plan, exercise count,
/// status, effort and stars. Tapping opens the workout (or runs [onTap]);
/// [extra] sits under the summary and [actions] below.
class ClientWorkoutCard extends StatelessWidget {
  const ClientWorkoutCard({
    super.key,
    required this.workout,
    this.actions = const [],
    this.showDate = true,
    this.onTap,
    this.extra,
  });

  final ClientWorkoutSummary workout;
  final List<Widget> actions;

  /// Home's Today cards leave the date out and show only the time.
  final bool showDate;

  /// Replaces opening the client's workout page, e.g. the coach's booking.
  final VoidCallback? onTap;

  /// Extra content under the summary, e.g. the overview's exercise lines.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final when = [
      if (showDate) DateFormat.yMMMEd(locale).format(workout.scheduledDate),
      if (workout.startTime != null) workout.startTime!,
    ].join(' · ');
    final details = [
      if (workout.planName != null) workout.planName!,
      l.workoutExerciseCount(workout.exerciseCount),
    ].join(' · ');
    final status = _status(l);
    final radius = BorderRadius.circular(AppTokens.radius);
    return Material(
      color: AppTokens.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: workout.missed ? AppTokens.warning : AppTokens.border,
        ),
        borderRadius: radius,
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap ?? () => context.go(Routes.workout(workout.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      workout.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (status != null) ...[const SizedBox(width: 8), status],
                ],
              ),
              if (when.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  when,
                  style: Theme.of(context).textTheme.bodyMedium?.muted,
                ),
              ],
              const SizedBox(height: 2),
              Text(
                details,
                style: Theme.of(context).textTheme.bodyMedium?.muted,
              ),
              if (extra != null) ...[const SizedBox(height: 8), extra!],
              if (workout.perceivedExertion != null || workout.rating != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      if (workout.perceivedExertion != null) ...[
                        const Icon(
                          Icons.bolt,
                          size: 16,
                          color: AppTokens.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Text('${workout.perceivedExertion}/10'),
                        const SizedBox(width: 12),
                      ],
                      for (var i = 0; i < (workout.rating ?? 0); i++)
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: AppTokens.accent,
                        ),
                    ],
                  ),
                ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget? _status(AppLocalizations l) {
    return switch (workout.status) {
      WorkoutStatus.completed => StatusBadge(
        StatusKind.success,
        l.workoutStatusCompleted,
      ),
      WorkoutStatus.skipped => StatusBadge(
        StatusKind.neutral,
        l.workoutStatusSkipped,
      ),
      WorkoutStatus.inProgress => StatusBadge(
        StatusKind.info,
        l.workoutStatusInProgress,
      ),
      _ when workout.missed => StatusBadge(
        StatusKind.warning,
        l.workoutStatusMissed,
      ),
      _ => null,
    };
  }
}
