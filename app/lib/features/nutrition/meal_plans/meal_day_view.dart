import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../foods/nutrition_format.dart';
import 'meal_plan_labels.dart';

/// "1850 kcal" and the macro line of [t].
String nutrientsSummary(AppLocalizations l, NumberFormat n, Nutrients t) =>
    '${n.format(t.kcal)} kcal · ${macroLine(l, n, protein: t.proteinG.toDouble(), carbs: t.carbsG.toDouble(), fat: t.fatG.toDouble())}';

/// A day's meals as read-only cards: type or name, time, totals, then items.
class MealDayView extends StatelessWidget {
  const MealDayView({super.key, required this.day});

  final MealPlanDay day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (day.meals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            l.mealPlanDayEmpty,
            style: const TextStyle(color: AppTokens.textMuted),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final meal in day.meals) ...[
          _MealCard(meal: meal),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final name = meal.name?.trim() ?? '';
    final time = meal.timeOfDay;
    const muted = TextStyle(color: AppTokens.textMuted);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  name.isEmpty ? mealTypeLabel(l, meal.mealType) : name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (time != null && time.length >= 5) ...[
                const SizedBox(width: 8),
                Text(time.substring(0, 5), style: muted),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(nutrientsSummary(l, n, meal.totals), style: muted),
          for (final item in meal.items) ...[
            const Divider(height: 20),
            _ItemRow(item: item),
          ],
        ],
      ),
    );
  }
}

/// The tags next to an item's name: Recipe, Library, Deleted food and
/// Deleted recipe.
List<String> mealItemTags(
  AppLocalizations l, {
  required bool isRecipe,
  FoodOwner? foodOwner,
  bool foodDeleted = false,
  bool recipeDeleted = false,
}) => [
  if (isRecipe) l.mealItemRecipe,
  if (isRecipe && recipeDeleted) l.mealItemRecipeDeleted,
  if (!isRecipe && foodOwner == FoodOwner.valueLibrary) l.foodOwnerLibrary,
  if (!isRecipe && foodDeleted) l.recipeFoodDeleted,
];

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final MealItem item;

  // Not `portionLabel`: that reads "1 egg = 50 g" (a food's portion size);
  // here we show how much was eaten, "2 egg (100 g)".
  String _foodAmount(NumberFormat n) {
    final grams = item.quantityG;
    final count = item.portionCount;
    final portion = item.portionName;
    final g = grams == null ? '' : '${n.format(grams)} g';
    if (count != null && portion != null) {
      return '${n.format(count)} $portion${g.isEmpty ? '' : ' ($g)'}';
    }
    return g;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final isRecipe = item.kind == MealItemKind.recipe;
    final title = (isRecipe ? item.recipeTitle : item.foodName) ?? '';
    final amount = isRecipe
        ? (item.servings == 1
              ? l.mealItemServingsOne
              : l.mealItemServings(n.format(item.servings ?? 0)))
        : _foodAmount(n);
    final tags = mealItemTags(
      l,
      isRecipe: isRecipe,
      foodOwner: item.foodOwner,
      foodDeleted: item.foodDeleted ?? false,
      recipeDeleted: item.recipeDeleted ?? false,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  for (final tag in tags)
                    Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('${n.format(item.nutrients.kcal)} kcal'),
          ],
        ),
        if (amount.isNotEmpty)
          Text(amount, style: const TextStyle(color: AppTokens.textMuted)),
        if (item.ingredients.isNotEmpty)
          MealItemIngredientsList(ingredients: item.ingredients),
      ],
    );
  }
}

/// A recipe item's ingredients, indented and small: name and grams.
class MealItemIngredientsList extends StatelessWidget {
  const MealItemIngredientsList({super.key, required this.ingredients});

  final List<MealItemIngredient> ingredients;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    const small = TextStyle(fontSize: 13, color: AppTokens.textMuted);
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final i in ingredients)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      i.foodDeleted
                          ? '${i.foodName} (${l.recipeFoodDeleted})'
                          : i.foodName,
                      style: small,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${n.format(i.quantityG)} g', style: small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
