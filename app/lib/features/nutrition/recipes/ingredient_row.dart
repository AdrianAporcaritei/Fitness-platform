import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../foods/food_amount_input.dart';
import '../foods/food_item_row.dart';
import '../foods/nutrition_format.dart';
import 'recipe_draft.dart';

/// One ingredient in the recipe editor: the food with its tags, the amount
/// and its unit, the saved values, and remove / move buttons. A null
/// callback disables its button.
class IngredientRow extends StatelessWidget {
  const IngredientRow({
    super.key,
    required this.ingredient,
    required this.onAmountChanged,
    required this.onUnitChanged,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
    this.errors = const [],
    this.enabled = true,
  });

  final IngredientDraft ingredient;
  final ValueChanged<String> onAmountChanged;

  /// True: the amount counts the food's portions.
  final ValueChanged<bool> onUnitChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  /// Error messages for this row (shown under it).
  final List<String> errors;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final i = ingredient;
    final saved = i.saved;
    final portionName = i.portionName;
    final portionG = i.portionG;
    return FoodItemRow(
      title: ItemTitle(
        title: i.foodName,
        tags: [
          if (i.foodOwner == FoodOwner.valueLibrary)
            ItemTag(l.foodOwnerLibrary),
          if (i.foodDeleted) ItemTag(l.recipeFoodDeleted, warn: true),
        ],
      ),
      enabled: enabled,
      removeTooltip: l.recipeRemoveIngredient,
      onRemove: onRemove,
      onMoveUp: onMoveUp,
      onMoveDown: onMoveDown,
      saved: saved != null && i.showsSaved
          ? ItemValues(
              kcal: saved.kcal,
              proteinG: saved.proteinG,
              carbsG: saved.carbsG,
              fatG: saved.fatG,
              fibreG: saved.fibreG,
            )
          : null,
      portion: portionName != null && portionG != null
          ? portionLabel(n, portionName, portionG)
          : null,
      body: FoodAmountInput(
        amountText: i.amountText,
        inPortions: i.inPortions,
        portionName: portionName,
        portionG: portionG,
        onAmountChanged: onAmountChanged,
        onUnitChanged: onUnitChanged,
        enabled: enabled,
        // The messages are listed under the row; '' only marks the field.
        errorText: errors.isEmpty ? null : '',
      ),
      errors: errors,
    );
  }
}
