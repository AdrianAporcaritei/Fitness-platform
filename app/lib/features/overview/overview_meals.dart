import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../nutrition/meal_plans/meal_plan_labels.dart';
import 'overview_tiles.dart';

/// The meals of the day: name (or meal type), up to three foods, kcal and an
/// eaten tick, then the extras; "Open day" goes to the diary day.
class OverviewMealsBlock extends StatelessWidget {
  const OverviewMealsBlock({
    super.key,
    required this.day,
    required this.onOpenDay,
  });

  final OverviewDay day;
  final VoidCallback onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final extras = day.extras;
    final empty = day.meals.isEmpty && extras.count == 0;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.overviewMeals, style: text.titleMedium)),
              TextButton(onPressed: onOpenDay, child: Text(l.overviewOpenDay)),
            ],
          ),
          const SizedBox(height: 4),
          if (empty)
            Text(l.overviewNothingLogged, style: text.bodyMedium?.muted),
          for (final meal in day.meals) _MealRow(meal),
          if (extras.count > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.overviewExtras(
                  extras.count,
                  overviewKcal(context, extras.kcal),
                ),
                style: text.bodyMedium?.muted,
              ),
            ),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow(this.meal);

  final OverviewMeal meal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = meal.name ?? '';
    final foods = [
      meal.foods.join(', '),
      if (meal.moreFoods > 0) l.overviewMoreItems(meal.moreFoods),
    ].where((s) => s.isNotEmpty).join(' ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            meal.eaten ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: meal.eaten ? AppTokens.success : AppTokens.textSubtle,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? mealTypeLabel(l, meal.mealType) : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                if (foods.isNotEmpty)
                  Text(
                    foods,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.muted,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${overviewKcal(context, meal.kcal)} kcal',
            style: text.labelLarge,
          ),
        ],
      ),
    );
  }
}
