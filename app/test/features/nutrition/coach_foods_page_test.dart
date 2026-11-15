import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/locale/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _list = '/coach/nutrition/foods';

FakeResponse _two(_) => FakeResponse.json(
  200,
  foodPageJson([
    foodJson(id: 'f1', name: 'Oats'),
    foodJson(id: 'f2', name: 'Rice', kcal100g: 130, fibre100g: null),
  ]),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
    .queryParameters;

void main() {
  testWidgets('libraryFilterRequestsLibraryScope', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', _two),
    );
    await t.tap(
      find.descendant(
        of: find.byType(SegmentedButton<FoodListScope>),
        matching: find.text('Library'),
      ),
    );
    await t.pumpAndSettle();
    expect(_lastQuery(api)['scope'], 'LIBRARY');
    expect(currentLocation(t), '$_list?scope=library');
  });

  testWidgets('scopeFromUrl', (t) async {
    final api = await pumpCoach(
      t,
      location: '$_list?scope=mine',
      setup: (api) => api.on('GET', '/foods', _two),
    );
    expect(_lastQuery(api)['scope'], 'MINE');
  });

  FakeResponse libraryList(_) => FakeResponse.json(
    200,
    foodPageJson([foodJson(id: 'f1', name: 'Apple', owner: 'LIBRARY')]),
  );

  testWidgets('libraryTileShowsLabelAndCopyOnly', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', libraryList),
    );
    expect(find.text('Library'), findsWidgets);
    expect(
      find.descendant(of: find.byType(Chip), matching: find.text('Library')),
      findsOneWidget,
    );
    await t.tap(find.text('Apple'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    expect(find.text('Copy to my foods'), findsOneWidget);
    expect(find.text('Delete food'), findsNothing);
    expect(find.text('Edit food'), findsNothing);
  });

  testWidgets('copyCallsEndpointAndReloads', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/foods', libraryList);
        api.on(
          'POST',
          '/foods/f1/copy',
          (_) => FakeResponse.json(201, foodJson()),
        );
      },
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Copy to my foods'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/foods/f1/copy'), 1);
    expect(find.text('Copied to your foods'), findsOneWidget);
    expect(api.count('GET', '/foods'), 2);
  });

  testWidgets('copyFoodNotFoundShowsNoSnackbarAndReloads', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/foods', libraryList);
        api.on(
          'POST',
          '/foods/f1/copy',
          (_) => FakeResponse.problem(404, 'FOOD_NOT_FOUND'),
        );
      },
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Copy to my foods'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/foods/f1/copy'), 1);
    expect(find.text('Copied to your foods'), findsNothing);
    expect(api.count('GET', '/foods'), 2);
  });

  testWidgets('languageChangeRefetchesList', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', _two),
    );
    expect(api.count('GET', '/foods'), 1);
    ProviderScope.containerOf(t.element(find.byType(Scaffold).first))
        .read(localeControllerProvider.notifier)
        .select('ro');
    await t.pumpAndSettle();
    expect(api.count('GET', '/foods'), 2);
  });

  testWidgets('listsFoods', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', _two),
    );
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.textContaining('389'), findsWidgets);
    expect(find.text('P 16.9g C 66.3g F 6.9g Fib 10.6g'), findsOneWidget);
    expect(find.text('Foods'), findsOneWidget);
  });

  testWidgets('searchUpdatesQuery', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', _two),
    );
    await t.enterText(find.byType(TextField), 'oat');
    await t.pump(const Duration(milliseconds: 100));
    expect(_lastQuery(api).containsKey('q'), isFalse);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'oat');
    expect(currentLocation(t), '$_list?q=oat');
  });

  testWidgets('newFoodOpensDialogAndRefreshes', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/foods', _two);
        api.on('POST', '/foods', (_) => FakeResponse.json(201, foodJson()));
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'New food'));
    await t.pumpAndSettle();
    Finder field(String l) => find.widgetWithText(TextFormField, l);
    await t.enterText(field('Name').first, 'Bar');
    await t.enterText(field('Calories (kcal)'), '300');
    await t.enterText(field('Protein (g)'), '10');
    await t.enterText(field('Carbs (g)'), '40');
    await t.enterText(field('Fat (g)'), '5');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/foods'), 1);
    expect(api.count('GET', '/foods'), 2);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('rowTapOpensEditDialog', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/foods', _two),
    );
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    expect(find.text('Edit food'), findsOneWidget);
  });

  testWidgets('deleteAsksAndRefreshes', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/foods', _two);
        api.on('DELETE', '/foods/f1', (_) => FakeResponse.json(204, null));
      },
    );
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete food'));
    await t.pumpAndSettle();
    expect(find.text('Delete Oats?'), findsOneWidget);
    expect(api.count('DELETE', '/foods/f1'), 0);
    await t.tap(find.widgetWithText(FilledButton, 'Delete food'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/foods/f1'), 1);
    expect(api.count('GET', '/foods'), 2);
  });

  testWidgets('showsEmptyState', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/foods',
        (_) => FakeResponse.json(200, foodPageJson([])),
      ),
    );
    expect(
      find.text('No foods yet. Add the foods you use most.'),
      findsOneWidget,
    );
  });

  testWidgets('showsNoMatchState', (t) async {
    await pumpCoach(
      t,
      location: '$_list?q=zzz',
      setup: (api) => api.on(
        'GET',
        '/foods',
        (_) => FakeResponse.json(200, foodPageJson([])),
      ),
    );
    expect(find.text('No food matches your search.'), findsOneWidget);
  });

  testWidgets('errorShowsRetry', (t) async {
    var fail = true;
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/foods',
        (r) => fail ? FakeResponse.problem(500, 'INTERNAL_ERROR') : _two(r),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Oats'), findsOneWidget);
  });
}
