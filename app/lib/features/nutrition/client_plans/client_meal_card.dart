import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../foods/food_item_row.dart';
import '../foods/nutrition_format.dart';
import '../meal_plans/meal_day_view.dart';
import '../meal_plans/meal_plan_labels.dart';
import 'macro_shares.dart';

/// One meal of a client's day: name or type, time, a kcal ring with the macro
/// split, then its items. A recipe item expands to its ingredients. What the
/// client changed is marked, worded for the viewer ([asCoach]).
///
/// Read-only unless given callbacks: [onItemTap] makes items tappable,
/// [onAdd] shows the add button, [menu] sits at the end of the title row and [eaten] (the tick) in front
/// of it.
class ClientMealCard extends StatelessWidget {
  const ClientMealCard({
    super.key,
    required this.meal,
    required this.asCoach,
    this.onItemTap,
    this.onAdd,
    this.menu,
    this.eaten,
  });

  final Meal meal;
  final bool asCoach;
  final ValueChanged<MealItem>? onItemTap;
  final VoidCallback? onAdd;
  final Widget? menu;
  final Widget? eaten;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = meal.name?.trim() ?? '';
    final time = meal.timeOfDay;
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
            children: [
              Expanded(
                child: Text(
                  name.isEmpty ? mealTypeLabel(l, meal.mealType) : name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (time != null && time.length >= 5)
                Text(
                  time.substring(0, 5),
                  style: const TextStyle(color: AppTokens.textMuted),
                ),
              ?eaten,
              ?menu,
            ],
          ),
          const SizedBox(height: 10),
          _Summary(totals: meal.totals),
          for (final item in meal.items) ...[
            const Divider(height: 24),
            _Item(item: item, asCoach: asCoach, onTap: onItemTap),
          ],
          if (onAdd != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l.mealCardAddItem),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.totals});

  final Nutrients totals;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final s = macroShares(totals);
    String pct(double v) => '${(v * 100).round()}%';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTokens.surface2,
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      child: Row(
        children: [
          KcalRing(key: const Key('meal-ring'), kcal: totals.kcal, shares: s),
          const SizedBox(width: 8),
          _Column(
            'protein',
            pct(s.protein),
            '${n.format(totals.proteinG)} g',
            l.mealMacroProteinShort,
            AppTokens.macroProtein,
          ),
          _Column(
            'carbs',
            pct(s.carbs),
            '${n.format(totals.carbsG)} g',
            l.mealMacroCarbsShort,
            AppTokens.macroCarbs,
          ),
          _Column(
            'fat',
            pct(s.fat),
            '${n.format(totals.fatG)} g',
            l.mealMacroFatShort,
            AppTokens.macroFat,
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column(this.id, this.pct, this.grams, this.label, this.color);

  final String id;
  final String pct;
  final String grams;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          pct,
          key: Key('meal-pct-$id'),
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        Text(grams, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppTokens.textMuted, fontSize: 12),
        ),
      ],
    ),
  );
}

/// A ring split into the protein, carbs and fat shares, with the kcal inside.
class KcalRing extends StatelessWidget {
  const KcalRing({super.key, required this.kcal, required this.shares});

  final num kcal;
  final MacroShares shares;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 76,
      child: CustomPaint(
        painter: _RingPainter(shares),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${kcal.round()}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Text(
                'kcal',
                style: TextStyle(color: AppTokens.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.shares);

  final MacroShares shares;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final total = shares.protein + shares.carbs + shares.fat;
    if (total <= 0) {
      canvas.drawArc(
        rect,
        0,
        2 * math.pi,
        false,
        paint..color = AppTokens.surface3,
      );
      return;
    }
    var start = -math.pi / 2;
    for (final (share, color) in [
      (shares.protein, AppTokens.macroProtein),
      (shares.carbs, AppTokens.macroCarbs),
      (shares.fat, AppTokens.macroFat),
    ]) {
      final sweep = share * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, false, paint..color = color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.shares != shares;
}

class _Item extends StatelessWidget {
  const _Item({required this.item, required this.asCoach, this.onTap});

  final MealItem item;
  final bool asCoach;
  final ValueChanged<MealItem>? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final isRecipe = item.kind == MealItemKind.recipe;
    final title = (isRecipe ? item.recipeTitle : item.foodName) ?? '';
    final amount = mealItemAmount(l, n, item);
    final tags = [
      ...mealItemTags(
        l,
        isRecipe: isRecipe,
        foodOwner: item.foodOwner,
        foodDeleted: item.foodDeleted ?? false,
        recipeDeleted: item.recipeDeleted ?? false,
      ),
      ...mealChangeTags(
        l,
        addedByClient: item.addedByClient,
        removed: item.removed,
        asCoach: asCoach,
      ),
    ];
    final nutrients = item.nutrients;
    Widget header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ItemTitle(title: title, tags: tags, struck: item.removed),
        ),
        const SizedBox(width: 8),
        Text('${n.format(nutrients.kcal)} kcal'),
      ],
    );
    final tap = onTap;
    if (tap != null) {
      header = InkWell(onTap: () => tap(item), child: header);
    }
    final details = [
      if (amount.isNotEmpty)
        ChangedAmount(
          current: amount,
          planned: !item.removed && mealItemAmountChanged(item)
              ? mealItemPlannedAmount(l, n, item)
              : null,
        ),
      Text(
        macroLine(
          l,
          n,
          protein: nutrients.proteinG.toDouble(),
          carbs: nutrients.carbsG.toDouble(),
          fat: nutrients.fatG.toDouble(),
          fibre: nutrients.fibreG.toDouble(),
        ),
        style: const TextStyle(color: AppTokens.textMuted),
      ),
    ];
    final Widget body;
    if (!isRecipe || item.ingredients.isEmpty) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [header, ...details],
      );
    } else {
      // Material: the tile's ink must not paint under the card's background.
      body = Material(
        type: MaterialType.transparency,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: header,
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: details,
            ),
            children: [
              MealItemIngredientsList(
                ingredients: item.ingredients,
                showChanges: true,
                asCoach: asCoach,
              ),
            ],
          ),
        ),
      );
    }
    return item.removed
        ? Opacity(
            key: const Key('meal-item-removed'),
            opacity: 0.5,
            child: body,
          )
        : body;
  }
}
