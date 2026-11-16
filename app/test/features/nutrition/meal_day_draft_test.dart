import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/nutrition/meal_plans/meal_day_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

Food _food({String? portionName, double? portionG}) => Food.fromJson(
  foodJson(id: 'f1', portionName: portionName, portionG: portionG),
);

RecipeSummary _recipe() => RecipeSummary.fromJson(recipeSummaryJson());

MealDraft _meal(
  List<MealItemDraft> items, {
  String time = '',
  String name = '',
}) => MealDraft(type: MealType.breakfast, name: name, time: time, items: items);

MealDayDraft _day(List<MealDraft> meals, {String notes = ''}) =>
    MealDayDraft(notes: notes, meals: meals);

void main() {
  test('toRequestFoodGramsAndPortions', () {
    final grams = MealItemDraft.fromFood(_food()).withAmount('12,5');
    final portions = MealItemDraft.fromFood(
      _food(portionName: 'egg', portionG: 50),
    ).withAmount('1,5');
    final errors = <String, String>{};
    final r = _day([
      _meal([grams, portions], time: '08:30', name: ' Bowl '),
    ], notes: ' hi ').toRequest(errors);
    expect(errors, isEmpty);
    expect(r!.notes, 'hi');
    final m = r.meals.single;
    expect(m.mealType, MealType.breakfast);
    expect(m.name, 'Bowl');
    expect(m.timeOfDay, '08:30');
    expect(m.items[0].kind, MealItemKind.food);
    expect(m.items[0].foodId, 'f1');
    expect(m.items[0].quantityG, 12.5);
    expect(m.items[0].portionCount, isNull);
    expect(m.items[1].quantityG, isNull);
    expect(m.items[1].portionCount, 1.5);
  });

  test('toRequestRecipeServings', () {
    final item = MealItemDraft.fromRecipe(_recipe()).withServings('1,5');
    final errors = <String, String>{};
    final r = _day([
      _meal([item]),
    ]).toRequest(errors)!;
    final i = r.meals.single.items.single;
    expect(i.kind, MealItemKind.recipe);
    expect(i.recipeId, 'r1');
    expect(i.servings, 1.5);
    expect(i.foodId, isNull);
    expect(r.meals.single.timeOfDay, isNull);
    expect(r.notes, isNull);
  });

  test('toRequestValidates', () {
    final food = MealItemDraft.fromFood(_food());
    final recipe = MealItemDraft.fromRecipe(_recipe());
    final errors = <String, String>{};
    final r = _day([
      _meal([
        food,
        recipe.withServings('0'),
        food.withAmount(''),
      ], time: '8:30'),
      _meal([recipe.withServings('21')]),
      _meal([recipe.withServings('x')], name: 'x' * 61),
      _meal([for (var i = 0; i < 31; i++) food]),
      for (var i = 0; i < 5; i++) _meal(const []),
    ], notes: 'n' * 2001).toRequest(errors);
    expect(r, isNull);
    expect(errors, {
      'notes': 'TOO_LONG',
      'meals': 'TOO_MANY',
      'meals[0].timeOfDay': 'INVALID',
      'meals[0].items[1].servings': 'OUT_OF_RANGE',
      'meals[0].items[2].quantityG': 'REQUIRED',
      'meals[1].items[0].servings': 'OUT_OF_RANGE',
      'meals[2].name': 'TOO_LONG',
      'meals[2].items[0].servings': 'OUT_OF_RANGE',
      'meals[3].items': 'TOO_MANY',
    });
  });

  test('timeAccepts0000To2359Only', () {
    for (final (time, ok) in [
      ('00:00', true),
      ('23:59', true),
      ('24:00', false),
      ('12:60', false),
      ('1230', false),
    ]) {
      final errors = <String, String>{};
      _day([_meal(const [], time: time)]).toRequest(errors);
      expect(errors.isEmpty, ok, reason: time);
    }
  });

  test('timeWithSpacesIsTrimmedAndValid', () {
    final errors = <String, String>{};
    final r = _day([_meal(const [], time: ' 08:30 ')]).toRequest(errors);
    expect(errors, isEmpty);
    expect(r!.meals.single.timeOfDay, '08:30');
  });

  test('newItemsStartAtDefaults', () {
    expect(MealItemDraft.fromFood(_food()).amountText, '100');
    final p = MealItemDraft.fromFood(_food(portionName: 'egg', portionG: 50));
    expect(p.amountText, '1');
    expect(p.inPortions, isTrue);
    expect(MealItemDraft.fromRecipe(_recipe()).servingsText, '1');
  });

  test('fromDayRoundTrip', () {
    final day = MealPlanDay.fromJson(
      mealPlanDayJson(
        notes: 'Prep ahead',
        meals: [
          mealJson(
            mealType: 'LUNCH',
            name: 'Bowl',
            timeOfDay: '12:30:00',
            items: [
              mealItemJson(quantityG: 12.5),
              {
                ...mealItemJson(
                  id: 'mi2',
                  foodId: 'f2',
                  foodName: 'Egg',
                  quantityG: null,
                  portionName: 'egg',
                  portionCount: 1.5,
                ),
                'portionG': 50,
              },
              mealItemJson(
                id: 'mi3',
                kind: 'RECIPE',
                recipeId: 'r1',
                recipeTitle: 'Oats',
                servings: 2.5,
              ),
            ],
          ),
        ],
      ),
    );
    final draft = MealDayDraft.fromDay(day, decimalSeparator: ',');
    expect(draft.notes, 'Prep ahead');
    final meal = draft.meals.single;
    expect(meal.type, MealType.lunch);
    expect(meal.time, '12:30');
    expect(meal.items[0].amountText, '12,5');
    expect(meal.items[1].amountText, '1,5');
    expect(meal.items[1].inPortions, isTrue);
    expect(meal.items[2].servingsText, '2,5');
    final errors = <String, String>{};
    final r = draft.toRequest(errors)!;
    expect(errors, isEmpty);
    expect(r.meals.single.timeOfDay, '12:30');
    expect(r.meals.single.items[0].quantityG, 12.5);
    expect(r.meals.single.items[1].portionCount, 1.5);
    expect(r.meals.single.items[2].servings, 2.5);
    expect(draft.sameContentAs(MealDayDraft.fromDay(day)), isFalse);
    expect(
      draft.sameContentAs(MealDayDraft.fromDay(day, decimalSeparator: ',')),
      isTrue,
    );
  });

  test('portionItemWhosePortionWasRemovedStartsInGrams', () {
    // Saved as 1.5 portions of 50 g; the food has since lost its portion.
    final item = MealItem.fromJson(
      mealItemJson(quantityG: 75, portionCount: 1.5),
    );
    final draft = MealItemDraft.fromItem(item, decimalSeparator: ',');
    expect(draft.hasPortion, isFalse);
    expect(draft.inPortions, isFalse);
    expect(draft.amountText, '75');
    expect(draft.showsSaved, isTrue);
    final errors = <String, String>{};
    final r = _day([
      _meal([draft]),
    ]).toRequest(errors);
    expect(errors, isEmpty);
    final i = r!.meals.single.items.single;
    expect(i.quantityG, 75);
    expect(i.portionCount, isNull);
    expect(draft.withAmount('80').showsSaved, isFalse);
  });
}
