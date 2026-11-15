import 'dart:convert';

import 'package:ana_fit_lab/features/nutrition/recipes/ingredient_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _list = '/coach/nutrition/recipes';
const _new = '/coach/nutrition/recipes/new';
const _editor = '/coach/nutrition/recipes/r1';
const _discard = 'Discard changes?';

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextField),
);

Finder _row(int i) => find.byType(IngredientRow).at(i);

Finder _amount(int i) =>
    find.descendant(of: _row(i), matching: find.byType(TextField));

String _text(WidgetTester t, Finder f) =>
    t.widget<TextField>(f).controller!.text;

Future<void> _type(WidgetTester t, Finder f, String text) async {
  await t.enterText(f, text);
  await t.pump();
}

Map<String, dynamic> _body(FakeApi api, String method) => jsonDecode(
  jsonEncode(api.requests.lastWhere((r) => r.method == method).data),
) as Map<String, dynamic>;

/// Scrolls [f] into view, then taps it.
Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pump();
}

Future<void> _save(WidgetTester t) async {
  final save = find.widgetWithText(FilledButton, 'Save');
  await t.ensureVisible(save);
  await t.pumpAndSettle();
  await t.tap(save);
  await t.pumpAndSettle();
}

/// The recipe loaded by the editor: oats in grams and an egg in portions.
Map<String, dynamic> _recipe({
  int servings = 2,
  double kcal = 155.6,
  List<Map<String, dynamic>>? ingredients,
}) => recipeJson(
  servings: servings,
  kcal: kcal,
  ingredients:
      ingredients ??
      [
        recipeIngredientJson(),
        recipeIngredientJson(
          id: 'ri2',
          foodId: 'f2',
          foodName: 'Egg',
          foodOwner: 'LIBRARY',
          portionName: 'egg',
          portionG: 50,
          quantityG: 100,
          portionCount: 2,
          kcal: 143,
        ),
      ],
);

Future<FakeApi> _pumpEditor(
  WidgetTester t, {
  Map<String, dynamic>? recipe,
  FakeHandler? get,
  FakeHandler? put,
  String locale = 'en',
  Size? size,
}) => pumpCoach(
  t,
  location: _editor,
  locale: locale,
  size: size,
  setup: (api) {
    api.on(
      'GET',
      '/recipes/r1',
      get ?? (_) => FakeResponse.json(200, recipe ?? _recipe()),
    );
    api.on(
      'PUT',
      '/recipes/r1',
      put ?? (_) => FakeResponse.json(200, recipe ?? _recipe()),
    );
    api.on(
      'GET',
      '/recipes',
      (_) => FakeResponse.json(200, recipePageJson(const [])),
    );
  },
);

void main() {
  testWidgets('newRecipeSavesAndNavigates', (t) async {
    final saved = recipeJson(
      title: 'Egg bowl',
      ingredients: [
        recipeIngredientJson(
          foodId: 'f2',
          foodName: 'Egg',
          portionName: 'egg',
          portionG: 50,
          quantityG: 50,
          portionCount: 1,
        ),
      ],
    );
    final api = await pumpCoach(
      t,
      location: _new,
      setup: (api) {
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
        api.on('POST', '/recipes', (_) => FakeResponse.json(201, saved));
        api.on('GET', '/recipes/r1', (_) => FakeResponse.json(200, saved));
        api.on(
          'GET',
          '/recipes',
          (_) => FakeResponse.json(200, recipePageJson(const [])),
        );
      },
    );
    expect(find.text('New recipe'), findsWidgets);
    expect(find.text('Totals are calculated when you save.'), findsOneWidget);
    await _type(t, _field('title'), 'Egg bowl');
    await _type(t, _field('servings'), '1');
    await _type(t, _field('prepMinutes'), '5');
    await _tap(t, find.text('Visible to my clients'));
    await t.pump();
    await _tap(t, find.text('Add ingredient'));
    await t.pumpAndSettle();
    await t.tap(find.text('Egg'));
    await t.pumpAndSettle();
    expect(_text(t, _amount(0)), '1');
    await _type(t, _amount(0), '1,5');
    await _save(t);

    expect(api.count('POST', '/recipes'), 1);
    final body = _body(api, 'POST');
    expect(body['title'], 'Egg bowl');
    expect(body['servings'], 1);
    expect(body['prepMinutes'], 5);
    expect(body['cookMinutes'], isNull);
    expect(body['visibility'], 'SHARED_WITH_CLIENTS');
    final ingredient = (body['ingredients'] as List).single as Map;
    expect(ingredient['foodId'], 'f2');
    expect(ingredient['portionCount'], 1.5);
    expect(ingredient['quantityG'], isNull);
    expect(currentLocation(t), _editor);
    expect(find.text('Recipe saved'), findsOneWidget);
    expect(find.text(_discard), findsNothing);
    expect(_text(t, _field('title')), 'Egg bowl');
  });

  testWidgets('editLoadsAndPuts', (t) async {
    final api = await _pumpEditor(
      t,
      put: (_) => FakeResponse.json(200, _recipe(servings: 4, kcal: 77.8)),
    );
    expect(find.text('Edit recipe'), findsOneWidget);
    expect(_text(t, _field('title')), 'Overnight oats');
    expect(_text(t, _field('servings')), '2');
    expect(_text(t, _amount(0)), '80');
    expect(_text(t, _amount(1)), '2');
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('311.2 kcal'), findsOneWidget);
    expect(find.text('155.6 kcal'), findsOneWidget);
    expect(find.text('Totals are calculated when you save.'), findsNothing);

    await _type(t, _field('servings'), '4');
    expect(find.text('Totals are calculated when you save.'), findsOneWidget);
    // An amount being edited hides the row's stored values.
    await _type(t, _amount(0), '90');
    expect(find.text('311.2 kcal'), findsNothing);
    await _type(t, _amount(0), '80');
    await _save(t);

    expect(api.count('PUT', '/recipes/r1'), 1);
    final body = _body(api, 'PUT');
    expect(body['servings'], 4);
    final ingredients = body['ingredients'] as List;
    expect(ingredients[0], {
      'foodId': 'f1',
      'quantityG': 80,
      'portionCount': null,
    });
    expect(ingredients[1], {
      'foodId': 'f2',
      'quantityG': null,
      'portionCount': 2,
    });
    expect(find.text('Recipe saved'), findsOneWidget);
    expect(find.text('77.8 kcal'), findsOneWidget);
    expect(find.text('Totals are calculated when you save.'), findsNothing);
    expect(currentLocation(t), _editor);
  });

  testWidgets('reorderAndRemove', (t) async {
    final api = await _pumpEditor(t);
    expect(
      t
          .widget<IconButton>(
            find.ancestor(
              of: find.descendant(
                of: _row(0),
                matching: find.byTooltip('Move up'),
              ),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await _tap(
      t,
      find.descendant(of: _row(0), matching: find.byTooltip('Move down')),
    );
    await t.pump();
    expect(
      find.descendant(of: _row(0), matching: find.text('Egg')),
      findsOneWidget,
    );
    await _tap(
      t,
      find.descendant(
        of: _row(1),
        matching: find.byTooltip('Remove ingredient'),
      ),
    );
    await t.pump();
    expect(find.byType(IngredientRow), findsOneWidget);
    await _save(t);
    final ingredients = _body(api, 'PUT')['ingredients'] as List;
    expect(ingredients, [
      {'foodId': 'f2', 'quantityG': null, 'portionCount': 2},
    ]);
  });

  testWidgets('unitToggleOnlyWithPortion', (t) async {
    final api = await _pumpEditor(t);
    final toggle = find.byType(SegmentedButton<bool>);
    expect(find.descendant(of: _row(0), matching: toggle), findsNothing);
    expect(find.descendant(of: _row(1), matching: toggle), findsOneWidget);
    // Switching to grams keeps the text: 2 g.
    await _tap(t, find.descendant(of: _row(1), matching: find.text('g')));
    await t.pump();
    expect(_text(t, _amount(1)), '2');
    await _save(t);
    final ingredients = _body(api, 'PUT')['ingredients'] as List;
    expect(ingredients[1], {
      'foodId': 'f2',
      'quantityG': 2,
      'portionCount': null,
    });
  });

  testWidgets('editorShowsDeletedFoodTag', (t) async {
    await _pumpEditor(
      t,
      recipe: _recipe(
        ingredients: [
          recipeIngredientJson(foodDeleted: true),
          recipeIngredientJson(id: 'ri2', foodId: 'f2', foodOwner: 'LIBRARY'),
        ],
      ),
    );
    expect(
      find.descendant(of: _row(0), matching: find.text('Deleted food')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _row(1), matching: find.text('Library')),
      findsOneWidget,
    );
    expect(find.text('Deleted food'), findsOneWidget);
  });

  testWidgets('serverFieldErrorShownOnRow', (t) async {
    await _pumpEditor(
      t,
      put: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'ingredients[1].foodId', 'code': 'FOOD_NOT_ALLOWED'},
          {'field': 'title', 'code': 'TOO_LONG'},
        ],
      ),
    );
    await _save(t);
    const message = "This food can't be used in a recipe.";
    expect(
      find.descendant(of: _row(1), matching: find.text(message)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _row(0), matching: find.text(message)),
      findsNothing,
    );
    expect(find.text('Too long'), findsOneWidget);

    // Moving a row clears the row errors (their indexes are stale).
    await _tap(
      t,
      find.descendant(of: _row(0), matching: find.byTooltip('Move down')),
    );
    await t.pump();
    expect(find.text(message), findsNothing);
  });

  testWidgets('localErrorsBlockSave', (t) async {
    final api = await _pumpEditor(t);
    await _type(t, _field('title'), ' ');
    await _type(t, _amount(0), '0');
    await _save(t);
    expect(api.count('PUT', '/recipes/r1'), 0);
    expect(find.text('Required'), findsOneWidget);
    expect(
      find.descendant(
        of: _row(0),
        matching: find.text('This value is out of the allowed range.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('notFoundLinksBack', (t) async {
    await _pumpEditor(
      t,
      get: (_) => FakeResponse.problem(404, 'RECIPE_NOT_FOUND'),
    );
    expect(find.text('Recipe not found.'), findsOneWidget);
    await t.tap(find.text('Back to recipes'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
  });

  testWidgets('leavingWithChangesAsks', (t) async {
    await _pumpEditor(t);
    await _type(t, _field('title'), 'Night oats');
    await t.tap(find.byTooltip('Back to recipes'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _editor);
    await t.tap(find.byTooltip('Back to recipes'));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
  });

  testWidgets('leavingWithoutChangesDoesNotAsk', (t) async {
    await _pumpEditor(t);
    await t.tap(find.byTooltip('Back to recipes'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _list);
  });

  testWidgets('fitsAt390px', (t) async {
    await _pumpEditor(
      t,
      locale: 'ro',
      size: const Size(390, 844),
      recipe: _recipe(
        ingredients: [
          recipeIngredientJson(
            foodName: 'Iaurt grecesc degresat cu fructe de pădure',
            foodOwner: 'LIBRARY',
            foodDeleted: true,
            portionName: 'cutie mare',
            portionG: 150,
            quantityG: 150,
            portionCount: 1,
          ),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Număr de porții'), findsOneWidget);
    final servings = t.getTopLeft(_field('servings'));
    final prep = t.getTopLeft(_field('prepMinutes'));
    final cook = t.getTopLeft(_field('cookMinutes'));
    expect(prep.dy, greaterThan(servings.dy));
    expect(cook.dy, greaterThan(prep.dy));
    await t.ensureVisible(_row(0));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Aliment șters'), findsOneWidget);
    expect(find.text('cutie mare'), findsOneWidget);
  });
}
