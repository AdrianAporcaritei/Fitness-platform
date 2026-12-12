import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/status_badge.dart';
import '../nutrition/foods/nutrition_format.dart';
import 'overview_format.dart';

/// Whole kcal in the app's locale: "1,640".
String overviewKcal(BuildContext context, num kcal) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
        .format(kcal.round());

/// The status colour of eaten against target kcal: success within ±10 %,
/// warning outside, neutral without a target.
Color onTargetColour(num eaten, num? target) =>
    statusColours(switch (onTarget(eaten, target)) {
      OnTarget.onTarget => StatusKind.success,
      OnTarget.off => StatusKind.warning,
      OnTarget.none => StatusKind.neutral,
    }).fg;

/// A tile: a muted title over [child]; tappable when [onTap] is set.
class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.child, this.onTap});

  final String title;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge?.muted),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

/// Eaten kcal of the day: a ring against the target with "N left" or
/// "N over", or the eaten kcal alone and "No target set".
class CaloriesTile extends StatelessWidget {
  const CaloriesTile({super.key, required this.day});

  final OverviewDay day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final eaten = day.eaten.kcal.round();
    final target = day.target?.kcal;
    final kcal = overviewKcal(context, eaten);
    if (target == null) {
      return _Tile(
        title: l.overviewCalories,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(kcal, style: text.headlineSmall),
                const SizedBox(width: 6),
                Text('kcal', style: text.bodyMedium?.muted),
              ],
            ),
            const SizedBox(height: 4),
            Text(l.overviewNoTarget, style: text.bodyMedium?.muted),
          ],
        ),
      );
    }
    final colour = onTargetColour(eaten, target);
    final left = target - eaten;
    return _Tile(
      title: l.overviewCalories,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 76,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  key: const Key('overview-kcal-ring'),
                  value: target > 0 ? (eaten / target).clamp(0.0, 1.0) : 1,
                  strokeWidth: 7,
                  color: colour,
                  backgroundColor: AppTokens.surface3,
                ),
                Center(child: Text(kcal, style: text.titleMedium)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '/ ${overviewKcal(context, target)} kcal',
                  style: text.bodyMedium?.muted,
                ),
                const SizedBox(height: 2),
                Text(
                  left >= 0
                      ? l.overviewKcalLeft(overviewKcal(context, left))
                      : l.overviewKcalOver(overviewKcal(context, -left)),
                  style: text.labelLarge?.copyWith(color: colour),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Protein, carbs and fat in grams; with a target "eaten / target g" and a
/// bar in the diary's macro colour.
class MacrosTile extends StatelessWidget {
  const MacrosTile({super.key, required this.day});

  final OverviewDay day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = day.target;
    final e = day.eaten;
    return _Tile(
      title: l.overviewMacros,
      child: Column(
        children: [
          _MacroRow(
            label: l.mealMacroProtein,
            eaten: e.proteinG,
            target: t?.proteinG,
            colour: AppTokens.macroProtein,
          ),
          const SizedBox(height: 8),
          _MacroRow(
            label: l.mealMacroCarbs,
            eaten: e.carbsG,
            target: t?.carbsG,
            colour: AppTokens.macroCarbs,
          ),
          const SizedBox(height: 8),
          _MacroRow(
            label: l.mealMacroFat,
            eaten: e.fatG,
            target: t?.fatG,
            colour: AppTokens.macroFat,
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.eaten,
    required this.target,
    required this.colour,
  });

  final String label;
  final num eaten;
  final num? target;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final n = nutritionNumber(context);
    final text = Theme.of(context).textTheme;
    final goal = target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.muted,
              ),
            ),
            Text(
              goal == null
                  ? '${n.format(eaten)} g'
                  : '${n.format(eaten)} / ${n.format(goal)} g',
              style: text.labelMedium,
            ),
          ],
        ),
        if (goal != null) ...[
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: goal > 0
                  ? (eaten / goal).clamp(0.0, 1.0)
                  : (eaten > 0 ? 1 : 0),
              minHeight: 5,
              color: colour,
              backgroundColor: AppTokens.surface3,
            ),
          ),
        ],
      ],
    );
  }
}

/// Completed over scheduled workouts of the week as segments, and the next
/// planned workout.
class WorkoutsWeekTile extends StatelessWidget {
  const WorkoutsWeekTile({super.key, required this.week});

  final OverviewWeek week;

  /// Above this many workouts one bar replaces the segments.
  static const _maxSegments = 14;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final done = week.workoutsCompleted;
    final all = week.workoutsScheduled;
    final next = week.next;
    final locale = Localizations.localeOf(context).toString();
    return _Tile(
      title: l.overviewWorkoutsWeek,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$done / $all', style: text.headlineSmall),
          if (all > 0) ...[
            const SizedBox(height: 8),
            if (all > _maxSegments)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (done / all).clamp(0.0, 1.0),
                  minHeight: 6,
                  color: AppTokens.success,
                  backgroundColor: AppTokens.surface3,
                ),
              )
            else
              Row(
                children: [
                  for (var i = 0; i < all; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i < done
                              ? AppTokens.success
                              : AppTokens.surface3,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
          ],
          const SizedBox(height: 8),
          Text(
            next == null
                ? l.overviewNonePlanned
                : l.overviewNext(
                    next.name,
                    DateFormat.MMMEd(locale).format(next.date),
                  ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.muted,
          ),
        ],
      ),
    );
  }
}

/// The latest weigh-in, its date and the change over 30 days; tapping opens
/// Progress.
class WeightTile extends StatelessWidget {
  const WeightTile({super.key, required this.weight, required this.onTap});

  final OverviewWeight? weight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final w = weight;
    final locale = Localizations.localeOf(context).toString();
    return _Tile(
      title: l.overviewWeight,
      onTap: onTap,
      child: w == null
          ? Text(l.overviewNoWeighIns, style: text.bodyMedium?.muted)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${nutritionNumber(context).format(w.kg)} kg',
                  style: text.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat.yMMMd(locale).format(w.measuredOn),
                  style: text.bodySmall?.muted,
                ),
                if (w.changeKg != null && w.comparedOn != null) ...[
                  const SizedBox(height: 4),
                  Text(weightChangeText(w, l), style: text.bodyMedium),
                ],
              ],
            ),
    );
  }
}
