import 'package:dio/dio.dart' show RequestOptions;
import 'package:ana_fit_lab/features/nutrition/diary/diary_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

const _client = 'c1';
const _date = '2026-11-18';

Map<String, dynamic> _foodItem({
  String? portionName,
  double? portionG,
  double? portionCount,
  bool addedByClient = false,
  bool removed = false,
  double kcal = 311,
}) => {
  ...mealItemJson(
    quantityG: 80,
    portionName: portionName,
    portionCount: portionCount,
    nutrients: nutrientsJson(kcal: kcal),
  ),
  'portionG': portionG,
  'addedByClient': addedByClient,
  'removed': removed,
};

Map<String, dynamic> _ingredient({
  String id = 'ing1',
  String name = 'Rice',
  double grams = 100,
  bool addedByClient = false,
  bool removed = false,
}) => {
  'id': id,
  'foodId': 'f9',
  'foodName': name,
  'foodOwner': 'OWN',
  'foodDeleted': false,
  'quantityG': grams,
  'portionCount': null,
  'originalQuantityG': addedByClient ? null : grams,
  'addedByClient': addedByClient,
  'removed': removed,
  'nutrients': nutrientsJson(kcal: 130),
};

Map<String, dynamic> _recipeItem({
  List<Map<String, dynamic>>? ingredients,
  double servings = 2,
}) => mealItemJson(
  kind: 'RECIPE',
  recipeId: 'r1',
  recipeTitle: 'Chicken rice',
  servings: servings,
  nutrients: nutrientsJson(kcal: 520),
  ingredients: ingredients ?? [_ingredient()],
);

Map<String, dynamic> _day(Map<String, dynamic> item, {bool editable = true}) =>
    {
      ...clientMealDayJson(
        date: _date,
        meals: [
          mealJson(items: [item]),
        ],
      ),
      'editable': editable,
    };

/// Pumps the day screen on 2026-11-18 showing [item]; [handlers] adds the
/// edit endpoints.
Future<FakeApi> _pump(
  WidgetTester t,
  Map<String, dynamic> item, {
  bool asCoach = false,
  bool editable = true,
  String locale = 'en',
  void Function(FakeApi api)? handlers,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onMealDays(
    api,
    _client,
    (r) => FakeResponse.json(200, _day(item, editable: editable)),
  );
  onDiaryDays(
    api,
    _client,
    diaryFromMealDays(
      (r) => FakeResponse.json(200, _day(item, editable: editable)),
    ),
  );
  handlers?.call(api);
  await pumpMealDayWidget(
    t,
    DiaryDayScreen(
      clientId: _client,
      date: DateTime(2026, 11, 18),
      asCoach: asCoach,
      onDateChanged: (_) {},
    ),
    api: api,
    locale: locale,
  );
  return api;
}

Finder get _sheetKcal => find.byKey(const Key('sheet-kcal'));

RequestOptions _last(FakeApi api, String method) =>
    api.requests.lastWhere((r) => r.method == method);

void main() {
  group('food item', () {
    testWidgets('gramsSaveSendsPatchAndShowsReturnedKcal', (t) async {
      final api = await _pump(
        t,
        _foodItem(),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(
            200,
            _day({..._foodItem(kcal: 467), 'quantityG': 120.0}),
          ),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      expect(_sheetKcal, findsOneWidget);
      expect(t.widget<Text>(_sheetKcal).data, '311 kcal');
      await t.enterText(find.byType(TextField), '120');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final body = _last(api, 'PATCH').data as Map;
      expect(body['quantityG'], 120);
      expect(body['portionCount'], isNull);
      expect(t.widget<Text>(_sheetKcal).data, '467 kcal');
    });

    testWidgets('portionsSaveSendsPortionCount', (t) async {
      final api = await _pump(
        t,
        _foodItem(portionName: 'bowl', portionG: 40, portionCount: 2),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(200, _day(_foodItem())),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      // Opens in portions as the item was entered in portions.
      await t.enterText(find.byType(TextField), '3');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final body = _last(api, 'PATCH').data as Map;
      expect(body['portionCount'], 3);
      expect(body['quantityG'], isNull);
    });

    testWidgets('invalidAmountShowsAMessageAndSendsNothing', (t) async {
      final api = await _pump(t, _foodItem());
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '99999');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('This value is out of the allowed range.'), findsOne);
      expect(api.requests.where((r) => r.method == 'PATCH'), isEmpty);
    });
  });

  group('recipe item', () {
    testWidgets('titleTapOpensTheSheetAndChevronStillExpands', (t) async {
      await _pump(t, _recipeItem());
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      expect(_sheetKcal, findsOneWidget);
      await t.tap(find.byIcon(Icons.close));
      await t.pumpAndSettle();
      expect(_sheetKcal, findsNothing);
      // The ingredient list is collapsed until the chevron is tapped.
      expect(find.text('Rice'), findsNothing);
      await t.tap(find.byIcon(Icons.expand_more));
      await t.pumpAndSettle();
      expect(find.text('Rice'), findsOneWidget);
      expect(_sheetKcal, findsNothing);
    });

    testWidgets('readOnlyDayDoesNotOpenTheSheet', (t) async {
      await _pump(t, _recipeItem(), editable: false);
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      expect(_sheetKcal, findsNothing);
    });

    testWidgets('servingsSaveAcceptsDecimalComma', (t) async {
      final api = await _pump(
        t,
        _recipeItem(),
        locale: 'ro',
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(200, _day(_recipeItem(servings: 1.5))),
        ),
      );
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, '1,5');
      await t.tap(find.text('Salvează'));
      await t.pumpAndSettle();
      expect((_last(api, 'PATCH').data as Map)['servings'], 1.5);
    });

    testWidgets('ingredientGramsChangeSendsPatchIngredient', (t) async {
      final api = await _pump(
        t,
        _recipeItem(),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-item-ingredients/ing1',
          (_) => FakeResponse.json(
            200,
            _day(_recipeItem(ingredients: [_ingredient(grams: 150)])),
          ),
        ),
      );
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      // The first field is the servings, the second the ingredient's grams.
      await t.enterText(find.byType(TextField).at(1), '150');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      final body = _last(api, 'PATCH').data as Map;
      expect(body['quantityG'], 150);
      expect(body['removed'], isNull);
    });

    testWidgets('unchangedIngredientGramsSendNothing', (t) async {
      final api = await _pump(t, _recipeItem());
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      await t.tap(find.byType(TextField).at(1));
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(api.requests.where((r) => r.method == 'PATCH'), isEmpty);
    });

    testWidgets('ingredientSwitchSendsRemoved', (t) async {
      final api = await _pump(
        t,
        _recipeItem(),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-item-ingredients/ing1',
          (_) => FakeResponse.json(
            200,
            _day(_recipeItem(ingredients: [_ingredient(removed: true)])),
          ),
        ),
      );
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect((_last(api, 'PATCH').data as Map)['removed'], true);
      expect(t.widget<Switch>(find.byType(Switch)).value, isFalse);
    });

    testWidgets('clientAddedIngredientAndCoachGetADeleteIcon', (t) async {
      final api = await _pump(
        t,
        _recipeItem(
          ingredients: [_ingredient(id: 'ing2', addedByClient: true)],
        ),
        handlers: (api) => api.on(
          'DELETE',
          '/clients/$_client/meal-item-ingredients/ing2',
          (_) => FakeResponse.json(200, _day(_recipeItem(ingredients: []))),
        ),
      );
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      expect(find.byType(Switch), findsNothing);
      await t.tap(find.byIcon(Icons.delete_outline));
      await t.pumpAndSettle();
      expect(
        api.count('DELETE', '/clients/$_client/meal-item-ingredients/ing2'),
        1,
      );
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('coachSeesDeleteIconsNotSwitches', (t) async {
      await _pump(t, _recipeItem(), asCoach: true);
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      expect(find.byType(Switch), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('addIngredientPicksFoodThenAmountThenPosts', (t) async {
      final api = await _pump(
        t,
        _recipeItem(),
        handlers: (api) {
          api.on(
            'GET',
            '/foods',
            (_) => FakeResponse.json(
              200,
              foodPageJson([foodJson(id: 'f1', name: 'Almonds')]),
            ),
          );
          api.on(
            'POST',
            '/clients/$_client/meal-items/mi1/ingredients',
            (_) => FakeResponse.json(
              200,
              _day(
                _recipeItem(
                  ingredients: [
                    _ingredient(),
                    _ingredient(id: 'ing3', name: 'Almonds', grams: 100),
                  ],
                ),
              ),
            ),
          );
        },
      );
      await t.tap(find.text('Chicken rice'));
      await t.pumpAndSettle();
      await t.tap(find.text('+ Ingredient'));
      await t.pumpAndSettle();
      await t.tap(find.text('Almonds'));
      await t.pumpAndSettle();
      expect(find.text('Amount of Almonds'), findsOneWidget);
      await t.tap(find.text('Add'));
      await t.pumpAndSettle();
      final body = _last(api, 'POST').data as Map;
      expect(body['foodId'], 'f1');
      expect(body['quantityG'], 100);
      expect(find.text('Almonds'), findsOneWidget);
    });
  });

  group('footer', () {
    testWidgets('clientPlannedItemCanBeRemovedNotDeleted', (t) async {
      final api = await _pump(
        t,
        _foodItem(),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(200, _day(_foodItem(removed: true))),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Put back'), findsNothing);
      await t.tap(find.text('Remove from meal'));
      await t.pumpAndSettle();
      expect((_last(api, 'PATCH').data as Map)['removed'], true);
      expect(_sheetKcal, findsNothing);
    });

    testWidgets('clientRemovedItemOffersPutBack', (t) async {
      final api = await _pump(
        t,
        _foodItem(removed: true),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(200, _day(_foodItem())),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      expect(find.text('Remove from meal'), findsNothing);
      await t.tap(find.text('Put back'));
      await t.pumpAndSettle();
      expect((_last(api, 'PATCH').data as Map)['removed'], false);
      // Stays open, now offering the opposite action.
      expect(_sheetKcal, findsOneWidget);
      expect(find.text('Remove from meal'), findsOneWidget);
    });

    testWidgets('clientAddedItemCanOnlyBeDeletedAfterConfirming', (t) async {
      final api = await _pump(
        t,
        _foodItem(addedByClient: true),
        handlers: (api) => api.on(
          'DELETE',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.json(200, {
            ...clientMealDayJson(date: _date),
            'editable': true,
          }),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      expect(find.text('Remove from meal'), findsNothing);
      await t.tap(find.widgetWithText(OutlinedButton, 'Delete'));
      await t.pumpAndSettle();
      expect(find.text('Delete this item?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(api.count('DELETE', '/clients/$_client/meal-items/mi1'), 0);
      await t.tap(find.widgetWithText(OutlinedButton, 'Delete'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(api.count('DELETE', '/clients/$_client/meal-items/mi1'), 1);
      expect(_sheetKcal, findsNothing);
      // Only the sheet closed, not the page under it.
      expect(find.byType(DiaryDayScreen), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('coachCanDeleteAnyItemButNeverRemove', (t) async {
      await _pump(t, _foodItem(), asCoach: true);
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      expect(find.text('Remove from meal'), findsNothing);
      expect(find.text('Put back'), findsNothing);
      expect(find.widgetWithText(OutlinedButton, 'Delete'), findsOneWidget);
    });
  });

  testWidgets('dayLockedClosesTheSheetShowsTheMessageAndReloadsTheDay', (
    t,
  ) async {
    final api = await _pump(
      t,
      _foodItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-items/mi1',
        (_) => FakeResponse.problem(409, 'DAY_LOCKED'),
      ),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    final before = api.count('GET', '/clients/$_client/diary/$_date');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsNothing);
    expect(find.text('This day can no longer be changed.'), findsOneWidget);
    // The diary under the sheet reloads.
    expect(
      api.count('GET', '/clients/$_client/diary/$_date'),
      greaterThan(before),
    );
  });

  testWidgets('otherErrorsStayInTheSheet', (t) async {
    await _pump(
      t,
      _foodItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-items/mi1',
        (_) => FakeResponse.problem(409, 'RELATIONSHIP_NOT_ACTIVE'),
      ),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsOneWidget);
    // The snackbar belongs to the sheet's own Scaffold, not the page's.
    final sheetScaffold = find
        .ancestor(of: _sheetKcal, matching: find.byType(Scaffold))
        .first;
    expect(
      find.descendant(
        of: sheetScaffold,
        matching: find.textContaining('coaching relationship'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('anEditThatFailsToDecodeDoesNotBlockTheNextEdit', (t) async {
    var calls = 0;
    final api = await _pump(
      t,
      _foodItem(),
      handlers: (api) =>
          api.on('PATCH', '/clients/$_client/meal-items/mi1', (_) {
            calls++;
            // First answer is not a day at all (decoding throws a TypeError).
            return calls == 1
                ? FakeResponse.json(200, {'unexpected': true})
                : FakeResponse.json(200, _day(_foodItem(kcal: 400)));
          }),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(api.count('PATCH', '/clients/$_client/meal-items/mi1'), 2);
    expect(find.textContaining('400'), findsWidgets);
  });

  testWidgets('itemNotFoundClosesTheSheetAndKeepsThePage', (t) async {
    await _pump(
      t,
      _foodItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-items/mi1',
        (_) => FakeResponse.problem(404, 'MEAL_ITEM_NOT_FOUND'),
      ),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsNothing);
    expect(find.text('This item no longer exists.'), findsOneWidget);
    expect(find.byType(DiaryDayScreen), findsOneWidget);
  });

  testWidgets('itemVanishingFromTheReturnedDayClosesTheSheetOnce', (t) async {
    await _pump(
      t,
      _foodItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-items/mi1',
        (_) => FakeResponse.json(200, {
          ...clientMealDayJson(date: _date),
          'editable': true,
        }),
      ),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsNothing);
    expect(find.byType(DiaryDayScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('typingGramsThenTappingDeleteDoesNotDropTheDelete', (t) async {
    final api = await _pump(
      t,
      _recipeItem(),
      asCoach: true,
      handlers: (api) {
        api.on('PATCH', '/clients/$_client/meal-item-ingredients/ing1', (
          _,
        ) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return FakeResponse.json(
            200,
            _day(_recipeItem(ingredients: [_ingredient(grams: 150)])),
          );
        });
        api.on(
          'DELETE',
          '/clients/$_client/meal-item-ingredients/ing1',
          (_) => FakeResponse.json(200, _day(_recipeItem(ingredients: []))),
        );
      },
    );
    await t.tap(find.text('Chicken rice'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(1), '150');
    // Leaving the field saves it; the tap on delete follows at once.
    FocusManager.instance.primaryFocus?.unfocus();
    await t.tap(find.byIcon(Icons.delete_outline));
    await t.pumpAndSettle();
    expect(
      api.count('PATCH', '/clients/$_client/meal-item-ingredients/ing1'),
      1,
    );
    expect(
      api.count('DELETE', '/clients/$_client/meal-item-ingredients/ing1'),
      1,
    );
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  for (final (code, field, text) in [
    ('TOO_MANY', 'ingredients', 'Too many items.'),
    ('FOOD_NOT_ALLOWED', 'foodId', "This food can't be used here."),
    ('OUT_OF_RANGE', 'servings', 'This value is out of the allowed range.'),
    ('NO_PORTION', 'amount', 'This food has no portion; enter grams.'),
  ]) {
    testWidgets('fieldError${code}ShowsItsOwnMessageInTheSheet', (t) async {
      await _pump(
        t,
        _foodItem(),
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meal-items/mi1',
          (_) => FakeResponse.problem(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': field, 'code': code},
            ],
          ),
        ),
      );
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.textContaining('Something went wrong'), findsNothing);
    });
  }

  testWidgets('anEditSavedAfterTheSheetClosedStillReloadsTheDay', (t) async {
    final api = await _pump(
      t,
      _recipeItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-item-ingredients/ing1',
        (_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return FakeResponse.json(
            200,
            _day(_recipeItem(ingredients: [_ingredient(grams: 150)])),
          );
        },
      ),
    );
    await t.tap(find.text('Chicken rice'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(1), '150');
    // Closing blurs the field, which queues the save while the sheet pops.
    await t.tap(find.byIcon(Icons.close));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsNothing);
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpAndSettle();
    expect(
      api.count('PATCH', '/clients/$_client/meal-item-ingredients/ing1'),
      1,
    );
    final gets = api.requests
        .where((r) => r.method == 'GET' && r.uri.path.endsWith('/diary/$_date'))
        .length;
    // The diary: opened (1) + close reload (2) + reload after the late save
    // (3).
    expect(gets, greaterThanOrEqualTo(3));
  });

  testWidgets('enterInAnIngredientFieldSendsOneRequest', (t) async {
    final api = await _pump(
      t,
      _recipeItem(),
      handlers: (api) => api.on(
        'PATCH',
        '/clients/$_client/meal-item-ingredients/ing1',
        (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return FakeResponse.json(
            200,
            _day(_recipeItem(ingredients: [_ingredient(grams: 150)])),
          );
        },
      ),
    );
    await t.tap(find.text('Chicken rice'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(1), '150');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(
      api.count('PATCH', '/clients/$_client/meal-item-ingredients/ing1'),
      1,
    );
  });

  testWidgets('invalidIngredientAmountShowsTheMessageAndSendsNothing', (
    t,
  ) async {
    final api = await _pump(t, _recipeItem());
    await t.tap(find.text('Chicken rice'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(1), '999999');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.text('This value is out of the allowed range.'), findsOne);
    expect(api.requests.where((r) => r.method == 'PATCH'), isEmpty);
  });

  testWidgets('phoneWidthShowsTheSheetWithoutOverflow', (t) async {
    await _pump(t, _recipeItem());
    t.view.physicalSize = const Size(390, 800);
    await t.pumpAndSettle();
    await t.tap(find.text('Chicken rice'));
    await t.pumpAndSettle();
    expect(_sheetKcal, findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
