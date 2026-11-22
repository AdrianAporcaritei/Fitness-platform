import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;

import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/nutrition/meal_plans/meal_day_draft.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _url = '/coach/nutrition/meal-plans/mp1/days/1';
const _planUrl = '/coach/nutrition/meal-plans/mp1';

Map<String, dynamic> _oats() => mealItemJson(
  foodName: 'Oats',
  quantityG: 80,
  nutrients: nutrientsJson(kcal: 300),
);

Map<String, dynamic> _recipeItem({
  String id = 'mi2',
  String title = 'Overnight oats',
}) => mealItemJson(
  id: id,
  kind: 'RECIPE',
  recipeId: 'r1',
  recipeTitle: title,
  servings: 2,
  nutrients: nutrientsJson(kcal: 311.2),
  ingredients: [
    {
      'id': 'mii1',
      'foodId': 'f1',
      'foodName': 'Rolled oats',
      'foodOwner': 'OWN',
      'foodDeleted': false,
      'quantityG': 80,
      'portionCount': null,
      'originalQuantityG': 80,
      'addedByClient': false,
      'removed': false,
      'nutrients': nutrientsJson(kcal: 300),
    },
  ],
);

Map<String, dynamic> _plan({
  List<Map<String, dynamic>>? meals,
  double kcal = 1234.5,
  int cycleDays = 1,
}) => mealPlanJson(
  name: 'Cut 2000',
  cycleDays: cycleDays,
  days: [
    for (var i = 0; i < cycleDays; i++)
      mealPlanDayJson(
        dayIndex: i,
        notes: 'Prep ahead',
        meals:
            meals ??
            [
              mealJson(items: [_oats()]),
            ],
        totals: nutrientsJson(kcal: kcal, proteinG: 100.5),
      ),
  ],
);

Future<FakeApi> _pump(
  WidgetTester t, {
  Map<String, dynamic>? plan,
  FakeHandler? put,
  String locale = 'en',
  Size? size,
  String url = _url,
}) => pumpCoach(
  t,
  location: url,
  locale: locale,
  size: size,
  setup: (api) {
    api.on(
      'GET',
      '/meal-plans',
      (_) => FakeResponse.json(200, mealPlanPageJson([])),
    );
    api.on(
      'GET',
      '/meal-plans/mp1',
      (_) => FakeResponse.json(200, plan ?? _plan()),
    );
    if (put != null) api.on('PUT', '/meal-plans/mp1/days/0', put);
    api.on(
      'GET',
      '/foods',
      (_) => FakeResponse.json(
        200,
        foodPageJson([
          foodJson(id: 'f2', name: 'Egg', portionName: 'egg', portionG: 50),
        ]),
      ),
    );
    api.on(
      'GET',
      '/recipes',
      (_) => FakeResponse.json(
        200,
        recipePageJson([recipeSummaryJson(title: 'Chia pudding')]),
      ),
    );
  },
);

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextField),
);

Finder _item(String name) => find.ancestor(
  of: find.text(name),
  matching: find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_ItemEditor',
  ),
);

Finder _itemField(String name) =>
    find.descendant(of: _item(name), matching: find.byType(TextField));

String _text(WidgetTester t, Finder f) =>
    t.widget<TextField>(f).controller!.text;

Future<void> _type(WidgetTester t, Finder f, String text) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.enterText(f, text);
  await t.pump();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Map<String, dynamic> _body(FakeApi api) => jsonDecode(
  jsonEncode(api.requests.lastWhere((r) => r.method == 'PUT').data),
) as Map<String, dynamic>;

List<MealType> _types(WidgetTester t) => [
  for (final w in t.widgetList<DropdownButtonFormField<MealType>>(
    find.byType(DropdownButtonFormField<MealType>),
  ))
    w.initialValue!,
];

void main() {
  testWidgets('loadsDayAndSaves', (t) async {
    final api = await _pump(
      t,
      put: (_) => FakeResponse.json(
        200,
        _plan(
          kcal: 999.5,
          meals: [
            mealJson(
              name: 'Bowl',
              timeOfDay: '08:30:00',
              items: [mealItemJson(quantityG: 80.4)],
            ),
          ],
        ),
      ),
    );
    expect(find.text('Day 1 · Cut 2000'), findsOneWidget);
    expect(_text(t, _field('notes')), 'Prep ahead');
    expect(_text(t, _itemField('Oats')), '80');
    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.textContaining('1,234.5 kcal'), findsOneWidget);
    expect(find.text('Totals are calculated when you save.'), findsNothing);

    await _type(t, _field('meals[0].time'), '08:30');
    expect(find.text('Totals are calculated when you save.'), findsOneWidget);
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));

    expect(api.count('PUT', '/meal-plans/mp1/days/0'), 1);
    final body = _body(api);
    expect(body['notes'], 'Prep ahead');
    final meal = (body['meals'] as List).single as Map;
    expect(meal['mealType'], 'BREAKFAST');
    expect(meal['timeOfDay'], '08:30');
    expect(meal['name'], isNull);
    final item = (meal['items'] as List).single as Map;
    expect(item['kind'], 'FOOD');
    expect(item['foodId'], 'f1');
    expect(item['quantityG'], 80);
    expect(item['portionCount'], isNull);
    expect(find.text('Day saved'), findsOneWidget);
    expect(find.text('Totals are calculated when you save.'), findsNothing);
    expect(find.textContaining('999.5 kcal'), findsOneWidget);
    expect(_text(t, _field('notes')), 'Prep ahead');
    // The draft is rebuilt from the returned day.
    expect(_text(t, _field('meals[0].name')), 'Bowl');
    expect(_text(t, _field('meals[0].time')), '08:30');
    expect(_text(t, _itemField('Oats')), '80.4');
    expect(api.count('GET', '/meal-plans/mp1'), 2);
  });

  testWidgets('savingRefreshesTemplateList', (t) async {
    final api = await _pump(t, put: (_) => FakeResponse.json(200, _plan()));
    // The list page sits under the editor in the route stack.
    final listLoads = api.count('GET', '/meal-plans');
    expect(listLoads, 1);
    await _type(t, _field('notes'), 'Changed');
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Day saved'), findsOneWidget);
    // Back on the list, it is reloaded (it is ordered by last change).
    appContainer(t).read(routerProvider).go('/coach/nutrition/meal-plans');
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/nutrition/meal-plans');
    expect(api.count('GET', '/meal-plans'), listLoads + 1);
  });

  testWidgets('addFoodAndRecipe', (t) async {
    final api = await _pump(t, put: (_) => FakeResponse.json(200, _plan()));
    await _tap(t, find.text('Add food'));
    await t.tap(find.text('Egg'));
    await t.pumpAndSettle();
    // The egg has a portion: it starts at 1 portion.
    expect(_text(t, _itemField('Egg')), '1');
    expect(find.text('egg'), findsWidgets);
    await _tap(t, find.text('Add recipe'));
    await t.tap(find.text('Chia pudding'));
    await t.pumpAndSettle();
    expect(_text(t, _itemField('Chia pudding')), '1');
    expect(find.text('Servings'), findsOneWidget);
    await _type(t, _itemField('Chia pudding'), '1,5');
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));

    final items =
        ((_body(api)['meals'] as List).single as Map)['items'] as List;
    expect(items, hasLength(3));
    expect(items[1], containsPair('foodId', 'f2'));
    expect(items[1], containsPair('portionCount', 1));
    expect(items[2], containsPair('kind', 'RECIPE'));
    expect(items[2], containsPair('recipeId', 'r1'));
    expect(items[2], containsPair('servings', 1.5));
  });

  testWidgets('addMealCyclesTypes', (t) async {
    await _pump(t, plan: _plan(meals: const []));
    for (var i = 0; i < 5; i++) {
      await _tap(t, find.text('Add meal'));
    }
    expect(_types(t), [
      MealType.breakfast,
      MealType.lunch,
      MealType.dinner,
      MealType.snack,
      MealType.breakfast,
    ]);
    for (var i = 0; i < 3; i++) {
      await _tap(t, find.text('Add meal'));
    }
    expect(_types(t), hasLength(maxMealsPerDay));
    expect(
      t
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Add meal'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('removeAndMoveItems', (t) async {
    final api = await _pump(
      t,
      plan: _plan(
        meals: [
          mealJson(
            items: [
              _oats(),
              mealItemJson(id: 'mi2', foodId: 'f2', foodName: 'Rice'),
              mealItemJson(id: 'mi3', foodId: 'f3', foodName: 'Tofu'),
            ],
          ),
          mealJson(id: 'm2', mealType: 'LUNCH', items: const []),
        ],
      ),
      put: (_) => FakeResponse.json(200, _plan()),
    );
    // Move Oats down: Rice, Oats, Tofu.
    await t.tap(
      find.descendant(of: _item('Oats'), matching: find.byTooltip('Move down')),
    );
    await t.pumpAndSettle();
    // Remove Tofu.
    await t.tap(
      find.descendant(of: _item('Tofu'), matching: find.byTooltip('Remove')),
    );
    await t.pumpAndSettle();
    expect(find.text('Tofu'), findsNothing);
    // Move the lunch above breakfast.
    await _tap(t, find.byTooltip('Move up').last);
    expect(_types(t), [MealType.lunch, MealType.breakfast]);
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));

    final meals = _body(api)['meals'] as List;
    expect((meals[0] as Map)['mealType'], 'LUNCH');
    final items = (meals[1] as Map)['items'] as List;
    expect([for (final i in items) (i as Map)['foodId']], ['f2', 'f1']);
  });

  testWidgets('serverFieldErrorOnItem', (t) async {
    await _pump(
      t,
      plan: _plan(
        meals: [
          mealJson(items: [_oats(), _recipeItem()]),
        ],
      ),
      put: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'meals[0].items[1].recipeId', 'code': 'RECIPE_NOT_ALLOWED'},
          {'field': 'meals[0].timeOfDay', 'code': 'INVALID'},
          {'field': 'meals[7].name', 'code': 'TOO_LONG'},
        ],
      ),
    );
    await _type(t, _field('notes'), 'x');
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));
    expect(
      find.descendant(
        of: _item('Overnight oats'),
        matching: find.text("This recipe can't be used here."),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _item('Oats'),
        matching: find.text("This recipe can't be used here."),
      ),
      findsNothing,
    );
    expect(find.text('Use HH:mm, e.g. 08:30'), findsOneWidget);
    // A path with no field on screen goes to the banner.
    expect(find.text('Too long'), findsOneWidget);

    // A structural edit drops the path errors.
    await t.tap(
      find.descendant(of: _item('Oats'), matching: find.byTooltip('Remove')),
    );
    await t.pumpAndSettle();
    expect(find.text("This recipe can't be used here."), findsNothing);
    expect(find.text('Use HH:mm, e.g. 08:30'), findsNothing);
  });

  testWidgets('editingAnItemClearsAllItsErrors', (t) async {
    await _pump(
      t,
      plan: _plan(
        meals: [
          mealJson(items: [_recipeItem()]),
        ],
      ),
      put: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'meals[0].items[0].recipeId', 'code': 'RECIPE_NOT_ALLOWED'},
          {'field': 'meals[0].items[0].servings', 'code': 'OUT_OF_RANGE'},
          {'field': 'meals[0].mealType', 'code': 'REQUIRED'},
          {'field': 'notes', 'code': 'TOO_LONG'},
        ],
      ),
    );
    await _type(t, _field('meals[0].name'), 'x');
    await _tap(t, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text("This recipe can't be used here."), findsOneWidget);
    // The meal type error is shown on the dropdown.
    expect(find.text('Required'), findsWidgets);
    expect(find.text('Too long'), findsOneWidget);
    await _type(t, _itemField('Overnight oats'), '3');
    expect(find.text("This recipe can't be used here."), findsNothing);
    // Other errors stay.
    expect(find.text('Too long'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('editedServingsHideScaledIngredients', (t) async {
    await _pump(
      t,
      plan: _plan(
        meals: [
          mealJson(items: [_recipeItem()]),
        ],
      ),
    );
    expect(find.text('Rolled oats'), findsOneWidget);
    await _type(t, _itemField('Overnight oats'), '3');
    expect(find.text('Rolled oats'), findsNothing);
  });

  testWidgets('leavingWithChangesAsks', (t) async {
    await _pump(t);
    await _type(t, _field('notes'), 'Changed');
    await t.tap(find.byTooltip('Back to plan'));
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _url);
    await t.tap(find.byTooltip('Back to plan'));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _planUrl);
  });

  testWidgets('leavingWithoutChangesDoesNotAsk', (t) async {
    await _pump(t);
    await t.tap(find.byTooltip('Back to plan'));
    await t.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(currentLocation(t), _planUrl);
  });

  testWidgets('missingDayShowsNotFound', (t) async {
    await _pump(t, url: '$_planUrl/days/3');
    expect(find.text('Meal plan not found.'), findsOneWidget);
    await t.tap(find.text('Back to plan'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _planUrl);
  });

  testWidgets('fitsAt390px', (t) async {
    await _pump(
      t,
      locale: 'ro',
      size: const Size(390, 844),
      plan: _plan(
        meals: [
          mealJson(
            name: 'Mic dejun cu nume foarte lung pentru ecran mic',
            items: [
              _recipeItem(
                title: 'Terci de ovăz cu fructe de pădure și iaurt grecesc',
              ),
              {
                ...mealItemJson(
                  id: 'mi3',
                  foodId: 'f2',
                  foodName: 'Iaurt grecesc degresat cu fructe de pădure',
                  foodOwner: 'LIBRARY',
                  quantityG: null,
                  portionName: 'cutie mare',
                  portionCount: 1,
                ),
                'portionG': 150,
              },
            ],
          ),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Ziua 1 · Cut 2000'), findsOneWidget);
    expect(find.text('Rolled oats'), findsOneWidget);
    expect(find.text('Porții'), findsOneWidget);
    await t.ensureVisible(find.text('Adaugă o masă'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // Name and time stack on a narrow screen.
    expect(
      t.getTopLeft(_field('meals[0].time')).dy,
      greaterThan(t.getTopLeft(_field('meals[0].name')).dy),
    );
  });
}
