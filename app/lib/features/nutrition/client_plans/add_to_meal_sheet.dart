import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../foods/food_form_dialog.dart';
import '../foods/food_picker_sheet.dart';
import '../foods/picker_sheet_scaffold.dart';
import '../recipes/recipe_picker_sheet.dart';

/// What the add-to-meal sheet returned.
sealed class AddChoice {
  const AddChoice();
}

class AddFood extends AddChoice {
  const AddFood(this.food);

  final Food food;
}

class AddRecipe extends AddChoice {
  const AddRecipe(this.recipe);

  final RecipeSummary recipe;
}

/// Opens the sheet to pick what to add to a meal: a food (or a new one) or a
/// recipe. A coach passes [clientId] to also see that client's foods.
/// Returns null when dismissed.
Future<AddChoice?> showAddToMealSheet(
  BuildContext context, {
  String? clientId,
}) => showPickerSheet<AddChoice>(context, _AddToMealSheet(clientId: clientId));

class _AddToMealSheet extends StatelessWidget {
  const _AddToMealSheet({this.clientId});

  final String? clientId;

  Future<void> _newFood(BuildContext context) async {
    final navigator = Navigator.of(context);
    final food = await showFoodFormDialog(context);
    if (food != null) navigator.pop(AddFood(food));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PickerSheetHeader(title: l.addToMealTitle),
          TabBar(
            tabs: [
              Tab(text: l.nutritionTabFoods),
              Tab(text: l.nutritionTabRecipes),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                FoodPickerList(
                  clientId: clientId,
                  onPick: (food) => Navigator.of(context).pop(AddFood(food)),
                  action: Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () => _newFood(context),
                      icon: const Icon(Icons.add),
                      label: Text(l.foodNew),
                    ),
                  ),
                ),
                RecipePickerList(
                  onPick: (recipe) =>
                      Navigator.of(context).pop(AddRecipe(recipe)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
