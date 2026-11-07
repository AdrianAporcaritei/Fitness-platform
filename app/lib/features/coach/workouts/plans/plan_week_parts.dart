import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'plan_days.dart';
import 'plan_workout_card.dart';

/// What the plan grid and week list do on their controls; the plan page runs
/// the action. While [enabled] is false (an action is running) every control
/// is disabled.
class PlanActions {
  const PlanActions({
    required this.enabled,
    required this.onAdd,
    required this.onOpen,
    required this.onMove,
    required this.onRemove,
    required this.onDuplicateWeek,
    required this.onDeleteWeek,
  });

  final bool enabled;
  final ValueChanged<int> onAdd;
  final ValueChanged<String> onOpen;
  final ValueChanged<PlanWorkoutSummary> onMove;
  final ValueChanged<PlanWorkoutSummary> onRemove;
  final ValueChanged<int> onDuplicateWeek;
  final ValueChanged<int> onDeleteWeek;
}

/// The plan's workouts by day index, in the server's order.
Map<int, List<PlanWorkoutSummary>> workoutsByDay(WorkoutPlan plan) {
  final byDay = <int, List<PlanWorkoutSummary>>{};
  for (final w in plan.workouts) {
    byDay.putIfAbsent(w.dayIndex, () => []).add(w);
  }
  return byDay;
}

/// "Week 3" and its menu: Duplicate week (disabled at [maxWeeks]) and Delete
/// week (absent when the plan has one week).
class PlanWeekHeader extends StatelessWidget {
  const PlanWeekHeader({
    super.key,
    required this.week,
    required this.weeks,
    required this.actions,
  });

  final int week;
  final int weeks;
  final PlanActions actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            l.planWeekTitle(week),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        PopupMenuButton<void>(
          key: Key('plan-week-menu-$week'),
          enabled: actions.enabled,
          icon: const Icon(Icons.more_horiz, color: AppTokens.textMuted),
          itemBuilder: (_) => [
            PopupMenuItem(
              enabled: weeks < maxWeeks,
              onTap: () => actions.onDuplicateWeek(week),
              child: Text(l.planDuplicateWeek),
            ),
            if (weeks > 1)
              PopupMenuItem(
                onTap: () => actions.onDeleteWeek(week),
                child: Text(
                  l.planDeleteWeek,
                  style: const TextStyle(color: AppTokens.errorText),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The cards of one day, stacked.
class PlanDayCards extends StatelessWidget {
  const PlanDayCards({
    super.key,
    required this.workouts,
    required this.actions,
  });

  final List<PlanWorkoutSummary> workouts;
  final PlanActions actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final w in workouts)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: PlanWorkoutCard(
            key: Key('plan-card-${w.id}'),
            workout: w,
            enabled: actions.enabled,
            onOpen: () => actions.onOpen(w.id),
            onMove: () => actions.onMove(w),
            onRemove: () => actions.onRemove(w),
          ),
        ),
    ],
  );
}

/// "+" for a day; disabled when the day already has [maxPerDay] workouts.
class PlanAddButton extends StatelessWidget {
  const PlanAddButton({
    super.key,
    required this.dayIndex,
    required this.count,
    required this.actions,
  });

  final int dayIndex;
  final int count;
  final PlanActions actions;

  @override
  Widget build(BuildContext context) => IconButton(
    key: Key('plan-add-$dayIndex'),
    tooltip: AppLocalizations.of(context).planAddWorkout,
    visualDensity: VisualDensity.compact,
    iconSize: 20,
    onPressed: actions.enabled && count < maxPerDay
        ? () => actions.onAdd(dayIndex)
        : null,
    icon: const Icon(Icons.add),
  );
}
