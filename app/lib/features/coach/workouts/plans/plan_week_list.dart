import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/theme/tokens.dart';
import 'plan_days.dart';
import 'plan_week_parts.dart';

/// The narrow plan view: a section per week with one line per weekday (day
/// name, cards, "+"). Scrolls with [header] above and [footer] below; weeks
/// are built lazily (a plan can have 52 weeks).
class PlanWeekList extends StatelessWidget {
  const PlanWeekList({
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
    final byDay = workoutsByDay(plan);
    final weeks = plan.weeks;
    return ListView.builder(
      key: const Key('plan-scroll'),
      padding: padding,
      // Header, the weeks, footer.
      itemCount: weeks + 2,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: header,
          );
        }
        if (i == weeks + 1) return footer;
        return _WeekSection(
          week: i,
          weeks: weeks,
          byDay: byDay,
          actions: actions,
        );
      },
    );
  }
}

class _WeekSection extends StatelessWidget {
  const _WeekSection({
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
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlanWeekHeader(week: week, weeks: weeks, actions: actions),
          for (var d = 0; d < 7; d++)
            _dayLine(locale, d, planDayIndex(week, d)),
        ],
      ),
    );
  }

  Widget _dayLine(String locale, int weekday, int dayIndex) {
    final workouts = byDay[dayIndex] ?? const [];
    return Padding(
      key: Key('plan-day-$dayIndex'),
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                planWeekdayName(locale, weekday),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTokens.textMuted,
                ),
              ),
            ),
          ),
          Expanded(
            child: PlanDayCards(workouts: workouts, actions: actions),
          ),
          PlanAddButton(
            dayIndex: dayIndex,
            count: workouts.length,
            actions: actions,
          ),
        ],
      ),
    );
  }
}
