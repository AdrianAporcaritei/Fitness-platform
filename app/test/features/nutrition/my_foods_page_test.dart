import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

FakeResponse _two(_) => FakeResponse.json(
  200,
  foodPageJson([
    foodJson(id: 'f1', name: 'Oats'),
    foodJson(id: 'f2', name: 'Rice', kcal100g: 130, fibre100g: null),
  ]),
);

Future<FakeApi> _pump(
  WidgetTester t, {
  void Function(FakeApi api)? setup,
}) async {
  final api = FakeApi();
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: 'CLIENT'),
      ),
    ),
  );
  setup?.call(api);
  await pumpApp(t, api: api, store: store, initialLocation: '/meals/foods');
  t.view.physicalSize = const Size(1280, 900);
  await t.pumpAndSettle();
  return api;
}

void main() {
  testWidgets('defaultsToMine', (t) async {
    final api = await _pump(t, setup: (api) => api.on('GET', '/foods', _two));
    final q = api.requests
        .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
        .queryParameters;
    expect(q['scope'], 'MINE');
    expect(find.text('All'), findsNothing);
  });

  FakeResponse libraryList(_) => FakeResponse.json(
    200,
    foodPageJson([foodJson(id: 'f1', name: 'Apple', owner: 'LIBRARY')]),
  );

  testWidgets('libraryFilterShowsLibrary', (t) async {
    final api = await _pump(
      t,
      setup: (api) => api.on(
        'GET',
        '/foods',
        (r) =>
            r.queryParameters['scope'] == 'LIBRARY' ? libraryList(r) : _two(r),
      ),
    );
    await t.tap(
      find.descendant(
        of: find.byType(SegmentedButton<FoodListScope>),
        matching: find.text('Library'),
      ),
    );
    await t.pumpAndSettle();
    final q = api.requests
        .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
        .queryParameters;
    expect(q['scope'], 'LIBRARY');
    expect(find.text('Apple'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Chip), matching: find.text('Library')),
      findsOneWidget,
    );
  });

  testWidgets('copyFromLibrary', (t) async {
    final api = await _pump(
      t,
      setup: (api) {
        api.on('GET', '/foods', libraryList);
        api.on(
          'POST',
          '/foods/f1/copy',
          (_) => FakeResponse.json(201, foodJson()),
        );
      },
    );
    await t.tap(
      find.descendant(
        of: find.byType(SegmentedButton<FoodListScope>),
        matching: find.text('Library'),
      ),
    );
    await t.pumpAndSettle();
    final before = api.count('GET', '/foods');
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    expect(find.text('Delete food'), findsNothing);
    await t.tap(find.text('Copy to my foods'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/foods/f1/copy'), 1);
    expect(find.text('Copied to your foods'), findsOneWidget);
    expect(api.count('GET', '/foods'), before + 1);
  });

  testWidgets('listsOnlyOwnFoods', (t) async {
    final api = await _pump(t, setup: (api) => api.on('GET', '/foods', _two));
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    final q = api.requests
        .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
        .queryParameters;
    expect(q['scope'], 'MINE');
  });

  testWidgets('createsFood', (t) async {
    final api = await _pump(
      t,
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
  });

  Future<void> confirmDelete(WidgetTester t) async {
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete food'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete food'));
    await t.pumpAndSettle();
  }

  testWidgets('deleteInUseShowsMessage', (t) async {
    final api = await _pump(
      t,
      setup: (api) {
        api.on('GET', '/foods', _two);
        api.on(
          'DELETE',
          '/foods/f1',
          (_) => FakeResponse.problem(409, 'FOOD_IN_USE'),
        );
      },
    );
    await confirmDelete(t);
    expect(api.count('DELETE', '/foods/f1'), 1);
    expect(
      find.text("This food is used in a meal plan, so it can't be deleted."),
      findsOneWidget,
    );
    expect(api.count('GET', '/foods'), 1);
    expect(find.text('Oats'), findsOneWidget);
  });

  testWidgets('deleteRefreshes', (t) async {
    final api = await _pump(
      t,
      setup: (api) {
        api.on('GET', '/foods', _two);
        api.on('DELETE', '/foods/f1', (_) => FakeResponse.json(204, null));
      },
    );
    await confirmDelete(t);
    expect(api.count('DELETE', '/foods/f1'), 1);
    expect(api.count('GET', '/foods'), 2);
  });
}
