import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/recipes/recipe_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

FakeResponse _two(_) => FakeResponse.json(
  200,
  recipePageJson([
    recipeSummaryJson(id: 'r1', title: 'Overnight oats'),
    recipeSummaryJson(id: 'r2', title: 'Lentil soup', servings: 4, kcal: 98.2),
  ]),
);

const _longTitle =
    'Overnight oats with chia seeds, Greek yogurt, blueberries, '
    'toasted almonds and a drizzle of honey';

/// The text [text] inside the recipe row titled [title].
Finder _inRow(String title, String text) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
  matching: find.text(text),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/recipes'))
    .queryParameters;

Future<FakeApi> _pump(
  WidgetTester t, {
  String locale = 'en',
  double width = 1000,
  List<RecipeSummary?>? picked,
  FakeHandler recipes = _two,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = FakeApi();
  api.on('GET', '/recipes', recipes);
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
                final r = await showRecipePickerSheet(context);
                picked?.add(r);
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
  testWidgets('listsRecipes', (t) async {
    await _pump(t);
    expect(find.text('Choose a recipe'), findsOneWidget);
    expect(find.text('Overnight oats'), findsOneWidget);
    expect(find.text('Lentil soup'), findsOneWidget);
    expect(_inRow('Overnight oats', '2 servings'), findsOneWidget);
    expect(_inRow('Overnight oats', '155.6 kcal per serving'), findsOneWidget);
    expect(_inRow('Lentil soup', '4 servings'), findsOneWidget);
    expect(_inRow('Lentil soup', '98.2 kcal per serving'), findsOneWidget);
  });

  testWidgets('searchSendsQuery', (t) async {
    final api = await _pump(t);
    await t.enterText(find.byType(TextField), 'oat');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'oat');
  });

  testWidgets('tapReturnsRecipe', (t) async {
    final picked = <RecipeSummary?>[];
    await _pump(t, picked: picked);
    await t.tap(find.text('Lentil soup'));
    await t.pumpAndSettle();
    expect(picked.single?.id, 'r2');
    expect(find.text('Choose a recipe'), findsNothing);
  });

  testWidgets('fitsAt390px', (t) async {
    await _pump(
      t,
      locale: 'ro',
      width: 390,
      recipes: (_) => FakeResponse.json(
        200,
        recipePageJson([
          recipeSummaryJson(id: 'r1', title: _longTitle),
          recipeSummaryJson(
            id: 'r2',
            title: 'Lentil soup',
            servings: 4,
            kcal: 98.2,
          ),
        ]),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Alege o rețetă'), findsOneWidget);
    expect(find.text(_longTitle), findsOneWidget);
    expect(_inRow(_longTitle, '2 porții'), findsOneWidget);
    expect(_inRow(_longTitle, '155,6 kcal pe porție'), findsOneWidget);
    expect(_inRow('Lentil soup', '4 porții'), findsOneWidget);
    expect(_inRow('Lentil soup', '98,2 kcal pe porție'), findsOneWidget);
    expect(t.getSize(find.text(_longTitle)).width, lessThanOrEqualTo(390));
  });
}
