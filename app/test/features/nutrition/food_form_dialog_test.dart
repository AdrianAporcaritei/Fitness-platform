import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_form_dialog.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_list_query.dart';
import 'package:ana_fit_lab/features/nutrition/foods/foods_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

// "Name" labels both the food name (first) and the portion name (last).
Finder _portionName(WidgetTester t) => _field('Name').last;
Finder _portionGrams() => _field('Grams');

String? _errorOf(WidgetTester t, Finder field) => t
    .widget<TextField>(
      find.descendant(of: field, matching: find.byType(TextField)),
    )
    .decoration!
    .errorText;

String? _error(WidgetTester t, String label) => _errorOf(t, _field(label));

Map<String, dynamic> _json(Object? data) =>
    jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

/// Opens the dialog from a button; [saved] receives what it popped.
Future<FakeApi> _open(
  WidgetTester t, {
  String locale = 'en',
  Food? initial,
  Size size = const Size(1280, 1400),
  void Function(FakeApi api)? setup,
  void Function(Food? saved)? onClosed,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = FakeApi();
  setup?.call(api);
  final overrides = await testOverrides(api: api);
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final saved = await showFoodFormDialog(
                  context,
                  initial: initial,
                );
                onClosed?.call(saved);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return api;
}

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save'));
  await t.pumpAndSettle();
}

Future<void> _fill(
  WidgetTester t, {
  String name = 'Bar',
  String kcal = '300',
  String protein = '10',
  String carbs = '40',
  String fat = '5',
}) async {
  await t.enterText(_field('Name').first, name);
  await t.enterText(_field('Calories (kcal)'), kcal);
  await t.enterText(_field('Protein (g)'), protein);
  await t.enterText(_field('Carbs (g)'), carbs);
  await t.enterText(_field('Fat (g)'), fat);
}

const _over = "Protein, carbs and fat together can't exceed 100 g per 100 g.";
const _overRo =
    'Proteinele, carbohidrații și grăsimile nu pot depăși împreună 100 g la 100 g.';
const _notFound = 'Food not found.';

void main() {
  testWidgets('formAcceptsDecimalComma', (t) async {
    Map<String, dynamic>? sent;
    Food? saved;
    await _open(
      t,
      locale: 'ro',
      setup: (api) => api.on('POST', '/foods', (r) {
        sent = _json(r.data);
        return FakeResponse.json(201, foodJson());
      }),
      onClosed: (f) => saved = f,
    );
    await t.enterText(_field('Nume').first, 'Baton');
    await t.enterText(_field('Calorii (kcal)'), '300');
    await t.enterText(_field('Proteine (g)'), '12,85');
    await t.enterText(_field('Carbohidrați (g)'), '40');
    await t.enterText(_field('Grăsimi (g)'), '5');
    await t.tap(find.widgetWithText(FilledButton, 'Salvează'));
    await t.pumpAndSettle();
    expect(sent!['protein100g'], 12.85);
    expect(sent!['name'], 'Baton');
    expect(saved?.id, 'f1');
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('formRefusesMacrosOver100', (t) async {
    final api = await _open(t, setup: (api) {});
    await _fill(t, protein: '50', carbs: '40', fat: '20');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(find.text(_over), findsOneWidget);
    expect(_error(t, 'Fat (g)'), isNull);
  });

  for (final server in [false, true]) {
    testWidgets('macrosOver100 readable at 390 px in RO (server=$server)', (
      t,
    ) async {
      final api = await _open(
        t,
        locale: 'ro',
        size: const Size(390, 1400),
        setup: (api) => api.on(
          'POST',
          '/foods',
          (_) => FakeResponse.problem(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': 'fat100g', 'code': 'MACROS_OVER_100'},
            ],
          ),
        ),
      );
      await t.enterText(_field('Nume').first, 'Baton');
      await t.enterText(_field('Calorii (kcal)'), '300');
      await t.enterText(_field('Proteine (g)'), '10');
      await t.enterText(_field('Carbohidrați (g)'), '40');
      await t.enterText(_field('Grăsimi (g)'), server ? '5' : '60');
      await t.tap(find.widgetWithText(FilledButton, 'Salvează'));
      await t.pumpAndSettle();
      expect(api.count('POST', '/foods'), server ? 1 : 0);
      final finder = find.text(_overRo);
      expect(finder, findsOneWidget);
      expect(t.renderObject<RenderParagraph>(finder).didExceedMaxLines, false);
      expect(_error(t, 'Grăsimi (g)'), isNull);
    });
  }

  testWidgets('round1 agrees with HALF_UP: 12.85 saves as 12.9', (t) async {
    // 33.35 * 3 = 100.05 -> three values of 33.4 = 100.2 > 100, as the server.
    final api = await _open(
      t,
      setup: (api) =>
          api.on('POST', '/foods', (_) => FakeResponse.json(201, foodJson())),
    );
    await _fill(t, protein: '33.35', carbs: '33.35', fat: '33.35');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(find.text(_over), findsOneWidget);
    // 12.85 rounds to 12.9: 12.9 + 87.2 > 100, but 12.9 + 87.1 = 100 saves.
    await _fill(t, protein: '12.85', carbs: '87.15', fat: '0');
    await _save(t);
    expect(find.text(_over), findsOneWidget);
    expect(api.count('POST', '/foods'), 0);
    await _fill(t, protein: '12.85', carbs: '87.1', fat: '0');
    await _save(t);
    expect(api.count('POST', '/foods'), 1);
  });

  testWidgets('editNotFoundInvalidatesList', (t) async {
    final initial = Food.fromJson(foodJson());
    final api = await _open(
      t,
      initial: initial,
      setup: (api) {
        api.on(
          'PUT',
          '/foods/f1',
          (_) => FakeResponse.problem(404, 'FOOD_NOT_FOUND'),
        );
        api.on(
          'GET',
          '/foods',
          (_) => FakeResponse.json(200, {
            'items': [],
            'page': 0,
            'size': 20,
            'totalItems': 0,
            'totalPages': 0,
          }),
        );
      },
    );
    final container = ProviderScope.containerOf(t.element(find.byType(Dialog)));
    final sub = container.listen(
      foodListProvider(const FoodListQuery()),
      (_, _) {},
    );
    addTearDown(sub.close);
    await t.pumpAndSettle();
    final before = api.count('GET', '/foods');
    await _save(t);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text(_notFound), findsOneWidget);
    expect(api.count('GET', '/foods'), before + 1);
  });

  testWidgets('formNeedsBothPortionFields', (t) async {
    final api = await _open(t);
    await _fill(t);
    await t.enterText(_portionName(t), 'bar');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(_errorOf(t, _portionGrams()), isNotNull);

    await t.enterText(_portionName(t), '');
    await t.enterText(_portionGrams(), '50');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(_errorOf(t, _portionName(t)), isNotNull);
  });

  testWidgets('formShowsServerFieldError', (t) async {
    await _open(
      t,
      setup: (api) => api.on(
        'POST',
        '/foods',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'kcal100g', 'code': 'OUT_OF_RANGE'},
          ],
        ),
      ),
    );
    await _fill(t);
    await _save(t);
    expect(
      _error(t, 'Calories (kcal)'),
      'This value is out of the allowed range.',
    );
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('editPrefillsAndPuts', (t) async {
    Map<String, dynamic>? sent;
    final initial = Food.fromJson(foodJson(portionName: 'cup', portionG: 80.5));
    await _open(
      t,
      initial: initial,
      setup: (api) => api.on('PUT', '/foods/f1', (r) {
        sent = _json(r.data);
        return FakeResponse.json(200, foodJson(name: 'Oats 2'));
      }),
    );
    expect(find.text('Edit food'), findsOneWidget);
    expect(
      t.widget<TextFormField>(_field('Name').first).controller!.text,
      'Oats',
    );
    expect(
      t.widget<TextFormField>(_field('Fibre (g, optional)')).controller!.text,
      '10.6',
    );
    expect(t.widget<TextFormField>(_portionGrams()).controller!.text, '80.5');
    await t.enterText(_field('Name').first, 'Oats 2');
    await _save(t);
    expect(sent!['name'], 'Oats 2');
    expect(sent!['kcal100g'], 389);
    expect(sent!['portionName'], 'cup');
    expect(sent!['portionG'], 80.5);
  });

  for (final width in [1280.0, 390.0]) {
    testWidgets('pairedFieldsShareARow at ${width.toInt()} px', (t) async {
      await _open(t, size: Size(width, 1400));
      double top(String label) => t.getTopLeft(_field(label)).dy;
      expect(t.getTopLeft(_portionName(t)).dy, top('Grams'));
      expect(top('Calories (kcal)'), top('Protein (g)'));
      expect(top('Carbs (g)'), top('Fat (g)'));
    });
  }
}
