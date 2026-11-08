import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';

/// A workout in the client's lists: name, date or time, plan, exercise count,
/// status, effort and stars. Tapping opens the workout; [actions] sit below.
class ClientWorkoutCard extends StatelessWidget {
  const ClientWorkoutCard({
    super.key,
    required this.workout,
    this.actions = const [],
    this.showDate = true,
  });

  final ClientWorkoutSummary workout;
  final List<Widget> actions;

  /// Home's Today cards leave the date out and show only the time.
  final bool showDate;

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
          color: workout.missed ? AppTokens.accent : AppTokens.border,
        ),
        borderRadius: radius,
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => context.go(Routes.workout(workout.id)),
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
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (status != null) ...[const SizedBox(width: 8), status],
                ],
              ),
              if (when.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(when, style: const TextStyle(color: AppTokens.textMuted)),
              ],
              const SizedBox(height: 2),
              Text(details, style: const TextStyle(color: AppTokens.textMuted)),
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
    final (label, color) = switch (workout.status) {
      WorkoutStatus.completed => (l.workoutStatusCompleted, AppTokens.success),
      WorkoutStatus.skipped => (l.workoutStatusSkipped, AppTokens.textMuted),
      WorkoutStatus.inProgress => (l.workoutStatusInProgress, AppTokens.accent),
      _ when workout.missed => (l.workoutStatusMissed, AppTokens.accent),
      _ => (null, null),
    };
    if (label == null) return null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color!),
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12)),
    );
  }
}
