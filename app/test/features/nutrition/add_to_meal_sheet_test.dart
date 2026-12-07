import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/client_plans/add_to_meal_sheet.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

const _client = 'c1';
const _date = '2026-11-18';

void _foodsAndRecipes(FakeApi api) {
  api.on(
    'GET',
    '/foods',
    (_) => FakeResponse.json(
      200,
      foodPageJson([
        foodJson(id: 'f1', name: 'Oats'),
        foodJson(id: 'f2', name: 'Apple', owner: 'LIBRARY'),
      ]),
    ),
  );
  api.on(
    'GET',
    '/recipes',
    (_) => FakeResponse.json(
      200,
      recipePageJson([recipeSummaryJson(id: 'r1', title: 'Overnight oats')]),
    ),
  );
}

Future<FakeApi> _pumpSheet(
  WidgetTester t, {
  String? clientId,
  List<AddChoice?>? picked,
}) async {
  t.view.physicalSize = const Size(1000, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = FakeApi();
  _foodsAndRecipes(api);
  await t.pumpWidget(
    ProviderScope(
      overrides: await testOverrides(api: api),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final choice = await showAddToMealSheet(
                  context,
                  clientId: clientId,
                );
                picked?.add(choice);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('Open'));
  await t.pumpAndSettle();
  return api;
}

Map<String, dynamic> _day({bool editable = true}) => {
  ...clientMealDayJson(
    date: _date,
    meals: [mealJson(items: [])],
  ),
  'editable': editable,
};

Future<FakeApi> _pumpDay(
  WidgetTester t, {
  bool asCoach = false,
  bool editable = true,
  void Function(FakeApi api)? handlers,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onDiaryDays(
    api,
    _client,
    diaryFromMealDays((_) => FakeResponse.json(200, _day(editable: editable))),
  );
  _foodsAndRecipes(api);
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
  );
  return api;
}

void main() {
  testWidgets('foodsTabListsFoodsWithOwnerTagsAndPickReturnsAddFood', (
    t,
  ) async {
    final picked = <AddChoice?>[];
    await _pumpSheet(t, picked: picked);
    expect(find.text('Add to meal'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Chip), matching: find.text('Library')),
      findsOneWidget,
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    expect((picked.single! as AddFood).food.id, 'f1');
    expect(find.text('Add to meal'), findsNothing);
  });

  testWidgets('recipesTabReturnsAddRecipe', (t) async {
    final picked = <AddChoice?>[];
    await _pumpSheet(t, picked: picked);
    await t.tap(find.widgetWithText(Tab, 'Recipes'));
    await t.pumpAndSettle();
    await t.tap(find.text('Overnight oats'));
    await t.pumpAndSettle();
    expect((picked.single! as AddRecipe).recipe.id, 'r1');
  });

  testWidgets('newFoodCreatesAFoodAndReturnsIt', (t) async {
    final picked = <AddChoice?>[];
    final api = await _pumpSheet(t, picked: picked);
    api.on(
      'POST',
      '/foods',
      (_) => FakeResponse.json(201, foodJson(id: 'f9', name: 'Tofu')),
    );
    await t.tap(find.text('New food'));
    await t.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Tofu');
    await t.enterText(fields.at(1), '76');
    await t.enterText(fields.at(2), '8');
    await t.enterText(fields.at(3), '2');
    await t.enterText(fields.at(4), '4');
    await t.tap(find.byType(FilledButton).last);
    await t.pumpAndSettle();
    expect((picked.single! as AddFood).food.id, 'f9');
    expect(api.count('POST', '/foods'), 1);
  });

  testWidgets('coachFoodQueryCarriesTheClientId', (t) async {
    final api = await _pumpSheet(t, clientId: _client);
    final query = api.requests
        .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
        .queryParameters;
    expect(query['clientId'], _client);
  });

  testWidgets('fullFlowPostsTheItemWithTheDialogsAmount', (t) async {
    final api = await _pumpDay(
      t,
      handlers: (api) => api.on(
        'POST',
        '/clients/$_client/meals/m1/items',
        (_) => FakeResponse.json(200, _day()),
      ),
    );
    await t.tap(find.text('Add food or recipe'));
    await t.pumpAndSettle();
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    expect(find.text('Amount of Oats'), findsOneWidget);
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    final body = api.requests.lastWhere((r) => r.method == 'POST').data as Map;
    expect(body['kind'], 'FOOD');
    expect(body['foodId'], 'f1');
    expect(body['quantityG'], 100);
  });

  testWidgets('coachFlowSendsTheClientIdToTheFoodQuery', (t) async {
    final api = await _pumpDay(t, asCoach: true);
    await t.tap(find.text('Add food or recipe'));
    await t.pumpAndSettle();
    final query = api.requests
        .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
        .queryParameters;
    expect(query['clientId'], _client);
  });

  testWidgets('recipeFlowPostsServings', (t) async {
    final api = await _pumpDay(
      t,
      handlers: (api) => api.on(
        'POST',
        '/clients/$_client/meals/m1/items',
        (_) => FakeResponse.json(200, _day()),
      ),
    );
    await t.tap(find.text('Add food or recipe'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(Tab, 'Recipes'));
    await t.pumpAndSettle();
    await t.tap(find.text('Overnight oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    final body = api.requests.lastWhere((r) => r.method == 'POST').data as Map;
    expect(body['kind'], 'RECIPE');
    expect(body['recipeId'], 'r1');
    expect(body['servings'], 1);
  });

  testWidgets('tooManyItemsShowsInASnackbar', (t) async {
    await _pumpDay(
      t,
      handlers: (api) => api.on(
        'POST',
        '/clients/$_client/meals/m1/items',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'items', 'code': 'TOO_MANY'},
          ],
        ),
      ),
    );
    await t.tap(find.text('Add food or recipe'));
    await t.pumpAndSettle();
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(
          AppLocalizations.of(t.element(find.byType(DiaryDayScreen)))
              .error_TOO_MANY,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('readOnlyDayHasNoAddButton', (t) async {
    await _pumpDay(t, editable: false);
    expect(find.text('Add food or recipe'), findsNothing);
  });
}
