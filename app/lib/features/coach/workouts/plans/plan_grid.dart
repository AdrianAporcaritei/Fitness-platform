import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/theme/tokens.dart';
import 'plan_days.dart';
import 'plan_week_parts.dart';

/// The wide plan view: Mon–Sun column headers, then one row per week with a
/// cell per day (cards and "+"). Scrolls with [header] above and [footer]
/// below; week rows are built lazily (a plan can have 52 weeks).
class PlanGrid extends StatelessWidget {
  const PlanGrid({
    super.key,
    required this.plan,
    required this.actions,
    required this.header,
    required this.footer,
    required this.padding,
  });

  final WorkoutPlan plan;
  final PlanActions actions;
  final Widget header;
  final Widget footer;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final byDay = workoutsByDay(plan);
    final weeks = plan.weeks;
    return ListView.builder(
      key: const Key('plan-scroll'),
      padding: padding,
      // Header, weekday names, the weeks, footer.
      itemCount: weeks + 3,
      itemBuilder: (context, i) {
        if (i == 0) return header;
        if (i == 1) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 6),
            child: Row(
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Text(
                      planWeekdayName(locale, d),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTokens.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }
        if (i == weeks + 2) {
          return Padding(padding: const EdgeInsets.only(top: 8), child: footer);
        }
        return _WeekRow(
          week: i - 1,
          weeks: weeks,
          byDay: byDay,
          actions: actions,
        );
      },
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.week,
    required this.weeks,
    required this.byDay,
    required this.actions,
  });

  final int week;
  final int weeks;
  final Map<int, List<PlanWorkoutSummary>> byDay;
  final PlanActions actions;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
    decoration: BoxDecoration(
      color: AppTokens.surface,
      border: Border.all(color: AppTokens.border),
      borderRadius: BorderRadius.circular(AppTokens.radius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlanWeekHeader(week: week, weeks: weeks, actions: actions),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (var d = 0; d < 7; d++) _cell(planDayIndex(week, d))],
        ),
      ],
    ),
  );

  Widget _cell(int dayIndex) {
    final workouts = byDay[dayIndex] ?? const [];
    return Expanded(
      child: Padding(
        key: Key('plan-day-$dayIndex'),
        padding: const EdgeInsets.only(right: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PlanDayCards(workouts: workouts, actions: actions),
            Align(
              alignment: Alignment.centerLeft,
              child: PlanAddButton(
                dayIndex: dayIndex,
                count: workouts.length,
                actions: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
