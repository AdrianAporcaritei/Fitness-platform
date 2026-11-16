import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/nutrition/coach/nutrition_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _list = '/coach/nutrition/recipes';

FakeResponse _two(_) => FakeResponse.json(
  200,
  recipePageJson([
    recipeSummaryJson(
      id: 'r1',
      title: 'Overnight oats',
      visibility: 'SHARED_WITH_CLIENTS',
    ),
    recipeSummaryJson(id: 'r2', title: 'Rice bowl', servings: 1),
  ]),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/recipes'))
    .queryParameters;

int _selectedTab(WidgetTester t) =>
    DefaultTabController.of(t.element(find.byType(TabBar))).index;

void main() {
  testWidgets('listsRecipes', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/recipes', _two),
    );
    expect(find.text('Overnight oats'), findsOneWidget);
    expect(find.text('Rice bowl'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Chip), matching: find.text('Shared')),
      findsOneWidget,
    );
    expect(find.text('2 servings'), findsOneWidget);
    expect(find.text('1 serving'), findsOneWidget);
    expect(find.text('155.6 kcal per serving'), findsWidgets);
    expect(find.text('P 6.8g C 26.5g F 2.8g Fib 4.3g'), findsWidgets);
  });

  testWidgets('listsRecipesInRomanian', (t) async {
    await pumpCoach(
      t,
      location: _list,
      locale: 'ro',
      setup: (api) => api.on('GET', '/recipes', _two),
    );
    expect(find.text('2 porții'), findsOneWidget);
    expect(find.text('155,6 kcal pe porție'), findsWidgets);
    expect(find.text('Partajată'), findsOneWidget);
  });

  testWidgets('searchUpdatesQuery', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/recipes', _two),
    );
    await t.enterText(find.byType(TextField), 'oat');
    await t.pump(const Duration(milliseconds: 100));
    expect(_lastQuery(api).containsKey('q'), isFalse);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'oat');
    expect(currentLocation(t), '$_list?q=oat');
  });

  testWidgets('newRecipeNavigates', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/recipes', _two),
    );
    await t.tap(find.widgetWithText(FilledButton, 'New recipe'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachRecipeNew);
  });

  testWidgets('rowTapOpensRecipe', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/recipes', _two);
        api.on(
          'GET',
          '/recipes/r1',
          (_) => FakeResponse.json(200, recipeJson()),
        );
      },
    );
    await t.tap(find.text('Overnight oats'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachRecipe('r1'));
  });

  testWidgets('deleteAsksAndRefreshes', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/recipes', _two);
        api.on('DELETE', '/recipes/r1', (_) => FakeResponse.json(204, null));
      },
    );
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete recipe'));
    await t.pumpAndSettle();
    expect(find.text('Delete Overnight oats?'), findsOneWidget);
    expect(api.count('DELETE', '/recipes/r1'), 0);
    await t.tap(find.widgetWithText(FilledButton, 'Delete recipe'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/recipes/r1'), 1);
    expect(api.count('GET', '/recipes'), 2);
  });

  testWidgets('deleteFailureShowsErrorAndRefreshes', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/recipes', _two);
        api.on(
          'DELETE',
          '/recipes/r1',
          (_) => FakeResponse.json(404, {'code': 'RECIPE_NOT_FOUND'}),
        );
      },
    );
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete recipe'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete recipe'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/recipes/r1'), 1);
    expect(find.text('Recipe not found.'), findsOneWidget);
    // The recipe may be gone already (another tab): the list reloads.
    expect(api.count('GET', '/recipes'), 2);
  });

  testWidgets('showsEmptyState', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/recipes',
        (_) => FakeResponse.json(200, recipePageJson([])),
      ),
    );
    expect(
      find.text('No recipes yet. Build one from your foods and the library.'),
      findsOneWidget,
    );
  });

  testWidgets('showsNoMatchState', (t) async {
    await pumpCoach(
      t,
      location: '$_list?q=zzz',
      setup: (api) => api.on(
        'GET',
        '/recipes',
        (_) => FakeResponse.json(200, recipePageJson([])),
      ),
    );
    expect(find.text('No recipe matches your search.'), findsOneWidget);
  });

  testWidgets('errorShowsRetry', (t) async {
    var fail = true;
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/recipes',
        (r) => fail ? FakeResponse.problem(500, 'INTERNAL_ERROR') : _two(r),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Overnight oats'), findsOneWidget);
  });

  testWidgets('recipesTabNavigates', (t) async {
    await pumpCoach(
      t,
      location: '/coach/nutrition/foods',
      setup: (api) {
        api.on(
          'GET',
          '/foods',
          (_) => FakeResponse.json(200, foodPageJson([])),
        );
        api.on('GET', '/recipes', _two);
      },
    );
    expect(_selectedTab(t), 0);
    await t.tap(find.widgetWithText(Tab, 'Recipes'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
    expect(_selectedTab(t), 1);
  });

  testWidgets('recipesTabSelectedOnEditorPath', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NutritionTabs(location: '/coach/nutrition/recipes/r1'),
        ),
      ),
    );
    expect(_selectedTab(t), 1);
  });
}
