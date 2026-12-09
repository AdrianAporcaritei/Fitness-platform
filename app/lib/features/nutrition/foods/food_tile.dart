import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/text_styles.dart';
import 'nutrition_format.dart';

/// One food in a list: name, per-100 g values, portion and (optionally) who
/// owns it.
class FoodTile extends StatelessWidget {
  const FoodTile({
    super.key,
    required this.food,
    this.onTap,
    this.trailing,
    this.showOwner = false,
  });

  final Food food;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final portionName = food.portionName;
    final portionG = food.portionG;
    final ownerLabel = switch (food.owner) {
      FoodOwner.coach => l.foodOwnerCoach,
      FoodOwner.client => l.foodOwnerClient,
      FoodOwner.valueLibrary => l.foodOwnerLibrary,
      _ => null,
    };
    final muted = Theme.of(context).textTheme.bodyMedium!.muted;
    return ListTile(
      onTap: onTap,
      title: Row(
        children: [
          Flexible(child: Text(food.name, overflow: TextOverflow.ellipsis)),
          if (showOwner && ownerLabel != null) ...[
            const SizedBox(width: 8),
            Chip(label: Text(ownerLabel), visualDensity: VisualDensity.compact),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l.foodPer100g} · ${n.format(food.kcal100g)} kcal',
            style: muted,
          ),
          Text(
            macroLine(
              l,
              n,
              protein: food.protein100g.toDouble(),
              carbs: food.carbs100g.toDouble(),
              fat: food.fat100g.toDouble(),
              fibre: food.fibre100g?.toDouble(),
            ),
            style: muted,
          ),
          if (portionName != null && portionG != null)
            Text(
              portionLabel(n, portionName, portionG.toDouble()),
              style: muted,
            ),
        ],
      ),
      trailing: trailing,
    );
  }
}
