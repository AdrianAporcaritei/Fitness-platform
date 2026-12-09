import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../foods/nutrition_format.dart';
import 'macro_shares.dart';

/// The day's totals: kcal rounded to a whole number, and protein, carbs, fat
/// (bars show their share of the macro kcal) and fibre in grams. With a
/// [target], kcal and the macros read "planned / target" and the bars show
/// planned over target (full and red once over). With [planned] (the diary
/// shows what was eaten as [totals]), a muted "Planned {kcal} kcal" line
/// follows the kcal.
class DaySummaryCard extends StatelessWidget {
  const DaySummaryCard({
    super.key,
    required this.totals,
    this.target,
    this.planned,
  });

  final Nutrients totals;
  final DayTarget? target;
  final Nutrients? planned;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final shares = macroShares(totals);
    final t = target;
    String grams(num v) => '${n.format(v)} g';
    String ratio(num v, num goal) => '${n.format(v)} / ${n.format(goal)} g';
    final kcal = totals.kcal.round();
    final plannedKcal = planned?.kcal.round();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                t == null ? '$kcal' : '$kcal / ${t.kcal}',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: t != null && kcal > t.kcal
                      ? AppTokens.errorText
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'kcal',
                style: Theme.of(context).textTheme.bodyMedium?.muted,
              ),
            ],
          ),
          if (plannedKcal != null)
            Text(
              l.diaryPlanned(plannedKcal),
              style: Theme.of(context).textTheme.bodyMedium?.muted,
            ),
          if (t != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: const Key('summary-bar-kcal'),
                value: _fill(kcal, t.kcal),
                minHeight: 6,
                color: kcal > t.kcal ? AppTokens.errorText : AppTokens.accent,
                backgroundColor: AppTokens.surface3,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Macro(
                label: l.mealMacroProtein,
                value: t == null
                    ? grams(totals.proteinG)
                    : ratio(totals.proteinG, t.proteinG),
                share: t == null
                    ? shares.protein
                    : _fill(totals.proteinG, t.proteinG),
                color: AppTokens.macroProtein,
                over: t != null && totals.proteinG > t.proteinG,
                barKey: const Key('summary-bar-protein'),
              ),
              _Macro(
                label: l.mealMacroCarbs,
                value: t == null
                    ? grams(totals.carbsG)
                    : ratio(totals.carbsG, t.carbsG),
                share: t == null
                    ? shares.carbs
                    : _fill(totals.carbsG, t.carbsG),
                color: AppTokens.macroCarbs,
                over: t != null && totals.carbsG > t.carbsG,
                barKey: const Key('summary-bar-carbs'),
              ),
              _Macro(
                label: l.mealMacroFat,
                value: t == null
                    ? grams(totals.fatG)
                    : ratio(totals.fatG, t.fatG),
                share: t == null ? shares.fat : _fill(totals.fatG, t.fatG),
                color: AppTokens.macroFat,
                over: t != null && totals.fatG > t.fatG,
                barKey: const Key('summary-bar-fat'),
              ),
              _Macro(label: l.mealMacroFibre, value: grams(totals.fibreG)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Planned over target, clamped to 1; a zero target is full once anything is planned.
double _fill(num planned, num goal) => goal > 0
    ? (planned / goal).clamp(0.0, 1.0).toDouble()
    : (planned > 0 ? 1.0 : 0.0);

class _Macro extends StatelessWidget {
  const _Macro({
    required this.label,
    required this.value,
    this.share,
    this.color,
    this.barKey,
    this.over = false,
  });

  final String label;
  final String value;
  final double? share;
  final Color? color;
  final Key? barKey;
  final bool over;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.muted,
          ),
          const SizedBox(height: 6),
          if (share != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: barKey,
                value: share,
                minHeight: 6,
                color: over ? AppTokens.errorText : color,
                backgroundColor: AppTokens.surface3,
              ),
            )
          else
            const SizedBox(height: 6),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: over ? AppTokens.errorText : null),
          ),
        ],
      ),
    ),
  );
}
