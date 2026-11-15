import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/library/draft_text_field.dart';
import '../foods/food_amount_input.dart';
import '../foods/food_item_row.dart';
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
/// error path it makes stale, [prefix] drops every error path starting with
/// it (an edited item). With neither, the items changed, so every meal and
/// item error is stale.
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
  final void Function(
    MealDraft Function(MealDraft) op, {
    String? field,
    String? prefix,
  })
  onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onAddFood;
  final VoidCallback? onAddRecipe;
  final bool enabled;

  String? _codeMessage(AppLocalizations l, String? code) =>
      code == null ? null : fieldErrorMessage(l, code);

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
                    errorText: _codeMessage(l, errors['$_path.mealType']),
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
                prefix: '$_path.items[$i].',
              ),
              onUnitChanged: (p) => onEdit(
                (m) => m.updateItem(i, (x) => x.withPortions(p)),
                prefix: '$_path.items[$i].',
              ),
              onServingsChanged: (v) => onEdit(
                (m) => m.updateItem(i, (x) => x.withServings(v)),
                prefix: '$_path.items[$i].',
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
    final showsSaved = saved != null && item.showsSaved;
    final marked = markedFields.isNotEmpty;
    final portionName = item.portionName;
    final portionG = item.portionG;
    return FoodItemRow(
      title: ItemTitle(
        title: item.isRecipe ? item.recipeTitle : item.foodName,
        tags: mealItemTags(
          l,
          isRecipe: item.isRecipe,
          foodOwner: item.foodOwner,
          foodDeleted: item.foodDeleted,
          recipeDeleted: item.recipeDeleted,
        ),
      ),
      enabled: enabled,
      removeTooltip: l.mealItemRemove,
      onRemove: onRemove,
      onMoveUp: onMoveUp,
      onMoveDown: onMoveDown,
      errors: errors,
      saved: showsSaved
          ? ItemValues(
              kcal: saved.nutrients.kcal,
              proteinG: saved.nutrients.proteinG,
              carbsG: saved.nutrients.carbsG,
              fatG: saved.nutrients.fatG,
            )
          : null,
      portion: !item.isRecipe && portionName != null && portionG != null
          ? portionLabel(n, portionName, portionG)
          : null,
      body: item.isRecipe
          ? Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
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
              ),
            )
          : FoodAmountInput(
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
      // The ingredients are scaled to the saved servings: hide them once the
      // servings change.
      footer: item.isRecipe && showsSaved && saved.ingredients.isNotEmpty
          ? MealItemIngredientsList(ingredients: saved.ingredients)
          : null,
    );
  }
}
