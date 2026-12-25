import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/status_badge.dart';
import '../../../core/widgets/user_avatar.dart';

/// "Today": this coach's workouts on each client's today, in the server's
/// order; a row opens the booking, whose Back returns to the dashboard.
class TodayStrip extends StatelessWidget {
  const TodayStrip({super.key, required this.workouts});

  final List<TodayWorkout> workouts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.dashboardToday, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < workouts.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppTokens.border),
                _Row(row: workouts[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The badge of a workout status: To do, In progress, Completed, Skipped.
(StatusKind, String) _badge(AppLocalizations l, WorkoutStatus s) => switch (s) {
  WorkoutStatus.completed => (StatusKind.success, l.workoutStatusCompleted),
  WorkoutStatus.inProgress => (StatusKind.info, l.workoutStatusInProgress),
  WorkoutStatus.skipped => (StatusKind.neutral, l.workoutStatusSkipped),
  WorkoutStatus.planned ||
  WorkoutStatus.$unknown => (StatusKind.neutral, l.dashboardStatusToDo),
};

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final TodayWorkout row;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final w = row.workout;
    final (kind, label) = _badge(l, w.status);
    return InkWell(
      onTap: () => context.go(Routes.coachBooking(w.id, fromDashboard: true)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(w.startTime ?? '—', style: text.labelLarge),
            ),
            UserAvatar(
              name: row.clientName,
              avatar: row.clientAvatar,
              radius: 16,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  Text(
                    w.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(kind, label),
          ],
        ),
      ),
    );
  }
}
