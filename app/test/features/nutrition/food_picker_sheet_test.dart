import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

FakeResponse _two(_) => FakeResponse.json(
  200,
  foodPageJson([
    foodJson(id: 'f1', name: 'Oats'),
    foodJson(id: 'f2', name: 'Apple', owner: 'LIBRARY'),
  ]),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/foods'))
    .queryParameters;

/// Pumps a page with an "Open" button; [picked] receives the sheet's result.
Future<FakeApi> _pump(
  WidgetTester t, {
  String locale = 'en',
  double width = 1000,
  List<Food?>? picked,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = FakeApi();
  api.on('GET', '/foods', _two);
  await t.pumpWidget(
    ProviderScope(
      overrides: await testOverrides(api: api),
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final food = await showFoodPickerSheet(context);
                picked?.add(food);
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

void main() {
  testWidgets('listsAllScopeByDefault', (t) async {
    final api = await _pump(t);
    expect(find.text('Choose a food'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(_lastQuery(api)['scope'], 'ALL');
    expect(
      find.descendant(of: find.byType(Chip), matching: find.text('Library')),
      findsOneWidget,
    );
  });

  testWidgets('filterSwitchesScope', (t) async {
    final api = await _pump(t);
    await t.tap(
      find.descendant(
        of: find.byType(SegmentedButton<FoodListScope>),
        matching: find.text('Library'),
      ),
    );
    await t.pumpAndSettle();
    expect(_lastQuery(api)['scope'], 'LIBRARY');
  });

  testWidgets('searchSendsQuery', (t) async {
    final api = await _pump(t);
    await t.enterText(find.byType(TextField), 'oat');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'oat');
  });

  testWidgets('tapReturnsFood', (t) async {
    final picked = <Food?>[];
    await _pump(t, picked: picked);
    await t.tap(find.text('Oats'));
    await t.pumpAndSettle();
    expect(picked.single?.id, 'f1');
    expect(find.text('Choose a food'), findsNothing);
  });

  testWidgets('fitsAt390px', (t) async {
    await _pump(t, locale: 'ro', width: 390);
    expect(t.takeException(), isNull);
    expect(find.text('Alege un aliment'), findsOneWidget);
    expect(find.text('Toate'), findsOneWidget);
    expect(find.text('Ale mele'), findsOneWidget);
    expect(find.text('Bibliotecă'), findsWidgets);
  });
}
