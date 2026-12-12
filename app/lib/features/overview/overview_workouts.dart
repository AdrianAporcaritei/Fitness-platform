import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/ui/app_card.dart';
import '../client/workouts/client_workout_card.dart';
import '../coach/workouts/calendar/calendar_dates.dart';
import 'overview_format.dart';

/// The buttons under a workout card of the overview (the client Home's
/// Start / Continue / Do it now / Skip). [isToday] is true when the chosen
/// day is the client's today; [isMissed] marks the missed list.
typedef OverviewWorkoutActions = List<Widget> Function(
  ClientWorkoutSummary w, {
  required bool isToday,
  required bool isMissed,
  required bool canAct,
});

/// The workouts of the chosen day (or "Rest day"), each with up to three
/// exercise lines, then the missed ones when the server sends any. The coach's
/// cards open the booking and never get [actions].
class OverviewWorkoutsBlock extends StatelessWidget {
  const OverviewWorkoutsBlock({
    super.key,
    required this.overview,
    required this.clientId,
    required this.isCoach,
    this.actions,
  });

  final ClientOverview overview;
  final String clientId;
  final bool isCoach;
  final OverviewWorkoutActions? actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final day = overview.day;
    final isToday = dateOnly(overview.date) == dateOnly(overview.today);
    // The client's running workout of this day is the banner's, not the list's.
    final running = overview.inProgress;
    final runningToday =
        !isCoach &&
        running != null &&
        dateOnly(running.scheduledDate) == dateOnly(overview.date);
    Widget card(OverviewWorkout w, {required bool isMissed}) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ClientWorkoutCard(
        workout: w.workout,
        showDate: isMissed,
        onTap: isCoach
            ? () => context.go(
                Routes.coachBooking(w.workout.id, clientId: clientId),
              )
            : null,
        extra: _ExerciseLines(w),
        actions: isCoach
            ? const []
            : actions?.call(
                    w.workout,
                    isToday: isToday,
                    isMissed: isMissed,
                    canAct: overview.canAct,
                  ) ??
                  const [],
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.overviewWorkout, style: text.titleMedium),
          if (day.workouts.isEmpty && !runningToday)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.overviewRestDay, style: text.bodyMedium?.muted),
            ),
          for (final w in day.workouts) card(w, isMissed: false),
          if (day.missed.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l.clientMissed, style: text.titleSmall?.muted),
            for (final w in day.missed) card(w, isMissed: true),
          ],
        ],
      ),
    );
  }
}

/// "Back squat · 4 × 6 · 90 kg" lines and "+N more".
class _ExerciseLines extends StatelessWidget {
  const _ExerciseLines(this.workout);

  final OverviewWorkout workout;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (workout.exercises.isEmpty && workout.moreExercises == 0) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in workout.exercises)
          Text(
            exerciseLineText(e, l),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall,
          ),
        if (workout.moreExercises > 0)
          Text(
            l.overviewMoreItems(workout.moreExercises),
            style: text.bodySmall?.muted,
          ),
      ],
    );
  }
}
