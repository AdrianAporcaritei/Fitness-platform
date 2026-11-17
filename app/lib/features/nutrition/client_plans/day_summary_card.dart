import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../foods/nutrition_format.dart';
import 'macro_shares.dart';

/// The day's totals: kcal rounded to a whole number, and protein, carbs, fat
/// (bars show their share of the macro kcal) and fibre in grams.
class DaySummaryCard extends StatelessWidget {
  const DaySummaryCard({super.key, required this.totals});

  final Nutrients totals;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final shares = macroShares(totals);
    String grams(num v) => '${n.format(v)} g';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${totals.kcal.round()}',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 6),
              const Text('kcal', style: TextStyle(color: AppTokens.textMuted)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Macro(
                label: l.mealMacroProtein,
                value: grams(totals.proteinG),
                share: shares.protein,
                color: AppTokens.macroProtein,
                barKey: const Key('summary-bar-protein'),
              ),
              _Macro(
                label: l.mealMacroCarbs,
                value: grams(totals.carbsG),
                share: shares.carbs,
                color: AppTokens.macroCarbs,
                barKey: const Key('summary-bar-carbs'),
              ),
              _Macro(
                label: l.mealMacroFat,
                value: grams(totals.fatG),
                share: shares.fat,
                color: AppTokens.macroFat,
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

class _Macro extends StatelessWidget {
  const _Macro({
    required this.label,
    required this.value,
    this.share,
    this.color,
    this.barKey,
  });

  final String label;
  final String value;
  final double? share;
  final Color? color;
  final Key? barKey;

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
            style: const TextStyle(
              color: AppTokens.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          if (share != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                key: barKey,
                value: share,
                minHeight: 6,
                color: color,
                backgroundColor: AppTokens.surface3,
              ),
            )
          else
            const SizedBox(height: 6),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}
