import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/library/draft_text_field.dart';
import '../foods/food_amount_input.dart';
import '../foods/nutrition_format.dart';
import 'meal_day_draft.dart';
import 'meal_day_view.dart';
import 'meal_plan_labels.dart';

/// Below this width the name and time fields stack.
const _narrowFields = 420.0;

/// Item error fields shown under the item.
const mealItemErrorFields = [
  'foodId',
  'quantityG',
  'portionCount',
  'recipeId',
  'servings',
];

/// One meal of the day editor: type, name, time, move / remove buttons and
/// its items with their amount inputs. A null callback disables its button.
///
/// [errors] are the day's errors by server path; this card reads the ones
/// under `meals[index]`. [onEdit] applies [op] to this meal; [field] is the
/// error path it makes stale (null: the items changed, so every error under
/// this day is stale).
class MealCardEditor extends StatelessWidget {
  const MealCardEditor({
    super.key,
    required this.meal,
    required this.index,
    required this.errors,
    required this.onEdit,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onAddFood,
    required this.onAddRecipe,
    this.enabled = true,
  });

  final MealDraft meal;
  final int index;
  final Map<String, String> errors;
  final void Function(MealDraft Function(MealDraft) op, {String? field}) onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onAddFood;
  final VoidCallback? onAddRecipe;
  final bool enabled;

  String get _path => 'meals[$index]';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final count = meal.items.length;
    final itemsError = errors['$_path.items'];
    return Container(
      key: ValueKey(meal.key),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DropdownButtonFormField<MealType>(
                  key: ValueKey('$_path.mealType'),
                  initialValue: meal.type,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l.mealType,
                    isDense: true,
                  ),
                  items: [
                    for (final t in const [
                      MealType.breakfast,
                      MealType.lunch,
                      MealType.dinner,
                      MealType.snack,
                    ])
                      DropdownMenuItem(
                        value: t,
                        child: Text(mealTypeLabel(l, t)),
                      ),
                  ],
                  onChanged: enabled
                      ? (t) {
                          if (t != null) {
                            onEdit(
                              (m) => m.copyWith(type: t),
                              field: '$_path.mealType',
                            );
                          }
                        }
                      : null,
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
                tooltip: l.mealRemove,
                onPressed: enabled ? onRemove : null,
                color: AppTokens.errorText,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _nameAndTime(l),
          for (var i = 0; i < count; i++) ...[
            const SizedBox(height: 12),
            _ItemEditor(
              key: ValueKey(meal.items[i].key),
              item: meal.items[i],
              enabled: enabled,
              errors: _itemErrors(l, i),
              markedFields: {
                for (final f in mealItemErrorFields)
                  if (errors.containsKey('$_path.items[$i].$f')) f,
              },
              onAmountChanged: (v) => onEdit(
                (m) => m.updateItem(i, (x) => x.withAmount(v)),
                field: _firstItemError(i),
              ),
              onUnitChanged: (p) => onEdit(
                (m) => m.updateItem(i, (x) => x.withPortions(p)),
                field: _firstItemError(i),
              ),
              onServingsChanged: (v) => onEdit(
                (m) => m.updateItem(i, (x) => x.withServings(v)),
                field: _firstItemError(i),
              ),
              onRemove: () => onEdit((m) => m.removeItem(i)),
              onMoveUp: i == 0
                  ? null
                  : () => onEdit((m) => m.moveItem(i, i - 1)),
              onMoveDown: i == count - 1
                  ? null
                  : () => onEdit((m) => m.moveItem(i, i + 1)),
            ),
          ],
          if (itemsError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                fieldErrorMessage(l, itemsError),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: enabled && count < maxItemsPerMeal
                    ? onAddFood
                    : null,
                icon: const Icon(Icons.add),
                label: Text(l.mealAddFood),
              ),
              OutlinedButton.icon(
                onPressed: enabled && count < maxItemsPerMeal
                    ? onAddRecipe
                    : null,
                icon: const Icon(Icons.add),
                label: Text(l.mealAddRecipe),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The error path of item [i] to clear when it is edited (all of its own).
  String? _firstItemError(int i) {
    for (final f in mealItemErrorFields) {
      final path = '$_path.items[$i].$f';
      if (errors.containsKey(path)) return path;
    }
    return null;
  }

  List<String> _itemErrors(AppLocalizations l, int i) => [
    for (final f in mealItemErrorFields)
      if (errors['$_path.items[$i].$f'] case final code?)
        fieldErrorMessage(l, code),
  ];

  Widget _nameAndTime(AppLocalizations l) {
    final nameCode = errors['$_path.name'];
    final timeCode = errors['$_path.timeOfDay'] ?? errors['$_path.time'];
    final timeBad = timeCode != null || !meal.timeIsValid;
    final name = DraftTextField(
      key: ValueKey('$_path.name'),
      value: meal.name,
      enabled: enabled,
      onChanged: (v) =>
          onEdit((m) => m.copyWith(name: v), field: '$_path.name'),
      decoration: InputDecoration(
        labelText: l.mealName,
        isDense: true,
        errorText: nameCode == null ? null : fieldErrorMessage(l, nameCode),
      ),
    );
    final time = DraftTextField(
      key: ValueKey('$_path.time'),
      value: meal.time,
      enabled: enabled,
      keyboardType: TextInputType.datetime,
      onChanged: (v) => onEdit(
        (m) => m.copyWith(time: v),
        field: errors.containsKey('$_path.time')
            ? '$_path.time'
            : '$_path.timeOfDay',
      ),
      decoration: InputDecoration(
        labelText: l.mealTime,
        isDense: true,
        errorText: (timeBad && meal.time.trim().isNotEmpty) || timeCode != null
            ? l.mealTimeInvalid
            : null,
        errorMaxLines: 2,
      ),
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth < _narrowFields
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [name, time],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: name),
                SizedBox(width: 160, child: time),
              ],
            ),
    );
  }
}

class _ItemEditor extends StatelessWidget {
  const _ItemEditor({
    super.key,
    required this.item,
    required this.enabled,
    required this.errors,
    required this.markedFields,
    required this.onAmountChanged,
    required this.onUnitChanged,
    required this.onServingsChanged,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final MealItemDraft item;
  final bool enabled;
  final List<String> errors;

  /// Which of [mealItemErrorFields] have an error (marks the input).
  final Set<String> markedFields;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<bool> onUnitChanged;
  final ValueChanged<String> onServingsChanged;
  final VoidCallback onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final saved = item.saved;
    const muted = TextStyle(color: AppTokens.textMuted);
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
    final tags = mealItemTags(
      l,
      isRecipe: item.isRecipe,
      foodOwner: item.foodOwner,
      foodDeleted: item.foodDeleted,
      recipeDeleted: item.recipeDeleted,
    );
    final marked = markedFields.isNotEmpty;
    final portionName = item.portionName;
    final portionG = item.portionG;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
      decoration: BoxDecoration(
        color: AppTokens.surface2,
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
                      item.isRecipe ? item.recipeTitle : item.foodName,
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
                tooltip: l.mealItemRemove,
                onPressed: enabled ? onRemove : null,
                color: AppTokens.errorText,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (saved != null && item.showsSaved) ...[
            Text('${n.format(saved.nutrients.kcal)} kcal', style: muted),
            Text(
              macroLine(
                l,
                n,
                protein: saved.nutrients.proteinG.toDouble(),
                carbs: saved.nutrients.carbsG.toDouble(),
                fat: saved.nutrients.fatG.toDouble(),
              ),
              style: muted,
            ),
          ],
          if (!item.isRecipe && portionName != null && portionG != null)
            Text(portionLabel(n, portionName, portionG), style: muted),
          const SizedBox(height: 8),
          if (item.isRecipe)
            SizedBox(
              width: 140,
              child: DraftTextField(
                value: item.servingsText,
                onChanged: onServingsChanged,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.mealItemServingsField,
                  isDense: true,
                  error: marked ? const SizedBox.shrink() : null,
                ),
              ),
            )
          else
            FoodAmountInput(
              amountText: item.amountText,
              inPortions: item.inPortions,
              portionName: portionName,
              portionG: portionG,
              onAmountChanged: onAmountChanged,
              onUnitChanged: onUnitChanged,
              enabled: enabled,
              // The messages are listed under the item; '' only marks it.
              errorText: marked ? '' : null,
            ),
          for (final message in errors)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(message, style: errorStyle),
            ),
          if (item.isRecipe && saved != null && saved.ingredients.isNotEmpty)
            MealItemIngredientsList(ingredients: saved.ingredients),
        ],
      ),
    );
  }
}
