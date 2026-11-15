import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/library/draft_text_field.dart';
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
    const muted = TextStyle(color: AppTokens.textMuted);
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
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
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      i.foodName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (i.foodOwner == FoodOwner.valueLibrary)
                      _Tag(l.foodOwnerLibrary),
                    if (i.foodDeleted)
                      _Tag(l.recipeFoodDeleted, color: AppTokens.errorText),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.recipeMoveUp,
                onPressed: enabled ? onMoveUp : null,
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: l.recipeMoveDown,
                onPressed: enabled ? onMoveDown : null,
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton(
                tooltip: l.recipeRemoveIngredient,
                onPressed: enabled ? onRemove : null,
                color: AppTokens.errorText,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (saved != null && i.showsSaved) ...[
            Text('${n.format(saved.kcal)} kcal', style: muted),
            Text(
              macroLine(
                l,
                n,
                protein: saved.proteinG.toDouble(),
                carbs: saved.carbsG.toDouble(),
                fat: saved.fatG.toDouble(),
                fibre: saved.fibreG.toDouble(),
              ),
              style: muted,
            ),
          ],
          if (portionName != null && portionG != null)
            Text(portionLabel(n, portionName, portionG), style: muted),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 112,
                child: DraftTextField(
                  value: i.amountText,
                  onChanged: onAmountChanged,
                  enabled: enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    // The message is shown under the row; this marks the field.
                    error: errors.isEmpty ? null : const SizedBox.shrink(),
                  ),
                ),
              ),
              if (i.hasPortion)
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    const ButtonSegment(value: false, label: Text('g')),
                    ButtonSegment(
                      value: true,
                      label: Text(
                        portionName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {i.inPortions},
                  onSelectionChanged: enabled
                      ? (s) => onUnitChanged(s.single)
                      : null,
                ),
            ],
          ),
          for (final message in errors)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(message, style: errorStyle),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label, style: TextStyle(color: color)),
    visualDensity: VisualDensity.compact,
  );
}
