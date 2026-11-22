import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../foods/food_item_row.dart';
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
List<ItemTag> mealItemTags(
  AppLocalizations l, {
  required bool isRecipe,
  FoodOwner? foodOwner,
  bool foodDeleted = false,
  bool recipeDeleted = false,
}) => [
  if (isRecipe) ItemTag(l.mealItemRecipe),
  if (isRecipe && recipeDeleted) ItemTag(l.mealItemRecipeDeleted, warn: true),
  if (!isRecipe && foodOwner == FoodOwner.valueLibrary)
    ItemTag(l.foodOwnerLibrary),
  if (!isRecipe && foodDeleted) ItemTag(l.recipeFoodDeleted, warn: true),
];

/// How much of an item is planned: "2 servings" for a recipe, "2 egg (100 g)"
/// or "65 g" for a food. Not `portionLabel`: that reads "1 egg = 50 g" (a
/// food's portion size).
String mealItemAmount(AppLocalizations l, NumberFormat n, MealItem item) {
  if (item.kind == MealItemKind.recipe) {
    return item.servings == 1
        ? l.mealItemServingsOne
        : l.mealItemServings(n.format(item.servings ?? 0));
  }
  final grams = item.quantityG;
  final count = item.portionCount;
  final portion = item.portionName;
  final g = grams == null ? '' : '${n.format(grams)} g';
  if (count != null && portion != null) {
    return '${n.format(count)} $portion${g.isEmpty ? '' : ' ($g)'}';
  }
  return g;
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final MealItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final isRecipe = item.kind == MealItemKind.recipe;
    final title = (isRecipe ? item.recipeTitle : item.foodName) ?? '';
    final amount = mealItemAmount(l, n, item);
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
              child: ItemTitle(title: title, tags: tags),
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

/// Whether the amount of a planned (not client-added) item differs from the
/// plan.
bool mealItemAmountChanged(MealItem item) {
  if (item.addedByClient) return false;
  return item.kind == MealItemKind.recipe
      ? item.originalServings != item.servings
      : item.originalQuantityG != item.quantityG ||
            item.originalPortionCount != item.portionCount;
}

/// The planned amount of [item], formatted like [mealItemAmount].
String mealItemPlannedAmount(
  AppLocalizations l,
  NumberFormat n,
  MealItem item,
) => mealItemAmount(
  l,
  n,
  item.kind == MealItemKind.recipe
      ? item.copyWith(servings: item.originalServings)
      : item.copyWith(
          quantityG: item.originalQuantityG,
          portionCount: item.originalPortionCount,
        ),
);

/// Tags for a client's change: added or removed. The wording follows the
/// viewer ([asCoach]).
List<ItemTag> mealChangeTags(
  AppLocalizations l, {
  required bool addedByClient,
  required bool removed,
  required bool asCoach,
}) => [
  if (addedByClient)
    ItemTag(asCoach ? l.mealChangeAddedByClient : l.mealChangeAddedByYou),
  if (removed)
    ItemTag(asCoach ? l.mealChangeRemovedByClient : l.mealChangeRemoved),
];

/// An amount; when [planned] is given it comes first, struck through.
class ChangedAmount extends StatelessWidget {
  const ChangedAmount({
    super.key,
    required this.current,
    this.planned,
    this.style = const TextStyle(color: AppTokens.textMuted),
  });

  final String current;
  final String? planned;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final planned = this.planned;
    if (planned == null) return Text(current, style: style);
    return Wrap(
      spacing: 6,
      children: [
        Text(
          planned,
          style: style.copyWith(decoration: TextDecoration.lineThrough),
        ),
        Text(current, style: style),
      ],
    );
  }
}

/// A recipe item's ingredients, indented and small: name and grams. With
/// [showChanges] it marks what the client changed ([asCoach] picks the
/// wording): a changed amount, an added ingredient, a removed one.
class MealItemIngredientsList extends StatelessWidget {
  const MealItemIngredientsList({
    super.key,
    required this.ingredients,
    this.showChanges = false,
    this.asCoach = false,
  });

  final List<MealItemIngredient> ingredients;
  final bool showChanges;
  final bool asCoach;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    const small = TextStyle(fontSize: 13, color: AppTokens.textMuted);
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final i in ingredients) _row(l, n, small, i)],
      ),
    );
  }

  Widget _row(
    AppLocalizations l,
    NumberFormat n,
    TextStyle small,
    MealItemIngredient i,
  ) {
    final removed = showChanges && i.removed;
    final changed =
        showChanges &&
        !i.addedByClient &&
        !removed &&
        i.originalQuantityG != null &&
        i.originalQuantityG != i.quantityG;
    final tags = showChanges
        ? mealChangeTags(
            l,
            addedByClient: i.addedByClient,
            removed: i.removed,
            asCoach: asCoach,
          )
        : const <ItemTag>[];
    final name = i.foodDeleted
        ? '${i.foodName} (${l.recipeFoodDeleted})'
        : i.foodName;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  name,
                  style: removed
                      ? small.copyWith(decoration: TextDecoration.lineThrough)
                      : small,
                ),
                for (final t in tags)
                  Chip(
                    label: Text(t.label),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ChangedAmount(
            current: '${n.format(i.quantityG)} g',
            planned: changed ? '${n.format(i.originalQuantityG)} g' : null,
            style: small,
          ),
        ],
      ),
    );
    return removed
        ? Opacity(
            key: const Key('meal-ingredient-removed'),
            opacity: 0.5,
            child: row,
          )
        : row;
  }
}
