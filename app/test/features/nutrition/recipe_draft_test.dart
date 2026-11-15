import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/nutrition/recipes/recipe_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

Food _food({String? portionName, double? portionG}) => Food.fromJson(
  foodJson(id: 'f1', portionName: portionName, portionG: portionG),
);

RecipeDraft _draft({
  String title = 'Oats',
  String servings = '2',
  String prep = '',
  String cook = '',
  List<IngredientDraft>? ingredients,
}) => RecipeDraft(
  title: title,
  servingsText: servings,
  prepText: prep,
  cookText: cook,
  description: '',
  instructions: '',
  shared: false,
  ingredients: ingredients ?? [IngredientDraft.fromFood(_food())],
);

void main() {
  test('fromFoodStartsAt100gOrOnePortion', () {
    final grams = IngredientDraft.fromFood(_food());
    expect(grams.amountText, '100');
    expect(grams.inPortions, isFalse);
    final portions = IngredientDraft.fromFood(
      _food(portionName: 'egg', portionG: 50),
    );
    expect(portions.amountText, '1');
    expect(portions.inPortions, isTrue);
    expect(portions.hasPortion, isTrue);
  });

  test('toRequestGrams', () {
    final d = _draft(
      ingredients: [IngredientDraft.fromFood(_food()).withAmount('12,5')],
    );
    final errors = <String, String>{};
    final req = d.toRequest(errors)!;
    expect(errors, isEmpty);
    final i = req.ingredients.single;
    expect(i.foodId, 'f1');
    expect(i.quantityG, 12.5);
    expect(i.portionCount, isNull);
    expect(req.title, 'Oats');
    expect(req.servings, 2);
    expect(req.visibility, RecipeVisibility.private);
    expect(req.description, isNull);
    expect(req.instructions, isNull);
    expect(req.prepMinutes, isNull);
  });

  test('toRequestPortions', () {
    final d = _draft(
      prep: '10',
      cook: '0',
      ingredients: [
        IngredientDraft.fromFood(_food(portionName: 'egg', portionG: 50))
            .withAmount('1,5'),
      ],
    );
    final errors = <String, String>{};
    final req = d.toRequest(errors)!;
    final i = req.ingredients.single;
    expect(i.portionCount, 1.5);
    expect(i.quantityG, isNull);
    expect(req.prepMinutes, 10);
    expect(req.cookMinutes, 0);
  });

  test('toRequestValidates', () {
    final errors = <String, String>{};
    expect(_draft(title: '  ', servings: '0').toRequest(errors), isNull);
    expect(errors['title'], 'REQUIRED');
    expect(errors['servings'], 'OUT_OF_RANGE');

    errors.clear();
    expect(_draft(ingredients: const []).toRequest(errors), isNull);
    expect(errors, {'ingredients': 'REQUIRED'});

    errors.clear();
    final zero = _draft(
      prep: '1441',
      ingredients: [
        IngredientDraft.fromFood(_food()),
        IngredientDraft.fromFood(_food()).withAmount('0'),
        IngredientDraft.fromFood(_food(portionName: 'egg', portionG: 50))
            .withAmount('0'),
      ],
    );
    expect(zero.toRequest(errors), isNull);
    expect(errors, {
      'prepMinutes': 'OUT_OF_RANGE',
      'ingredients[1].quantityG': 'OUT_OF_RANGE',
      'ingredients[2].portionCount': 'OUT_OF_RANGE',
    });

    errors.clear();
    final blank = _draft(
      servings: '',
      ingredients: [IngredientDraft.fromFood(_food()).withAmount(' ')],
    );
    expect(blank.toRequest(errors), isNull);
    expect(errors, {
      'servings': 'REQUIRED',
      'ingredients[0].quantityG': 'REQUIRED',
    });
  });

  test('toRequestChecksPortionGrams', () {
    // 2000 g × 3 = 6000 g, over the 5000 g limit.
    final d = _draft(
      ingredients: [
        IngredientDraft.fromFood(_food(portionName: 'tub', portionG: 2000))
            .withAmount('3'),
      ],
    );
    final errors = <String, String>{};
    expect(d.toRequest(errors), isNull);
    expect(errors, {'ingredients[0].portionCount': 'OUT_OF_RANGE'});
  });

  test('fromRecipeUsesPortions', () {
    final recipe = Recipe.fromJson(
      recipeJson(
        servings: 3,
        visibility: 'SHARED_WITH_CLIENTS',
        ingredients: [
          recipeIngredientJson(quantityG: 12.5),
          recipeIngredientJson(
            id: 'ri2',
            foodId: 'f2',
            foodName: 'Egg',
            foodOwner: 'LIBRARY',
            portionName: 'egg',
            portionG: 50,
            quantityG: 75,
            portionCount: 1.5,
          ),
        ],
      ),
    );
    final d = RecipeDraft.fromRecipe(recipe, decimalSeparator: ',');
    expect(d.title, 'Overnight oats');
    expect(d.servingsText, '3');
    expect(d.prepText, '');
    expect(d.shared, isTrue);
    final a = d.ingredients[0];
    expect(a.inPortions, isFalse);
    expect(a.amountText, '12,5');
    final b = d.ingredients[1];
    expect(b.inPortions, isTrue);
    expect(b.amountText, '1,5');
    expect(b.foodOwner, FoodOwner.valueLibrary);
    expect(b.portionName, 'egg');
    expect(b.saved?.id, 'ri2');

    // An unchanged draft builds the same request again.
    final req = d.toRequest({})!;
    expect(req.visibility, RecipeVisibility.sharedWithClients);
    expect(req.ingredients[0].quantityG, 12.5);
    expect(req.ingredients[1].portionCount, 1.5);
    expect(
      d.sameContentAs(RecipeDraft.fromRecipe(recipe, decimalSeparator: ',')),
      isTrue,
    );
  });

  test('editedRowsHideSavedValues', () {
    final recipe = Recipe.fromJson(recipeJson());
    final row = RecipeDraft.fromRecipe(recipe).ingredients.single;
    expect(row.showsSaved, isTrue);
    expect(row.withAmount('90').showsSaved, isFalse);
    expect(row.withAmount('90').withAmount('80').showsSaved, isTrue);
    expect(IngredientDraft.fromFood(_food()).showsSaved, isFalse);
  });

  test('moveAndRemove', () {
    final a = IngredientDraft.fromFood(_food());
    final b = IngredientDraft.fromFood(_food());
    final d = _draft(ingredients: [a, b]);
    expect(a.key == b.key, isFalse);
    expect(d.moveIngredient(0, 1).ingredients, [b, a]);
    expect(d.removeIngredient(0).ingredients, [b]);
    expect(d.addIngredient(a).ingredients.length, 3);
  });
}
