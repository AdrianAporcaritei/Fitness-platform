import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

String? _error(WidgetTester t, String label) => t
    .widget<TextField>(
      find.descendant(of: _field(label), matching: find.byType(TextField)),
    )
    .decoration!
    .errorText;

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
  await t.enterText(_field('Name'), name);
  await t.enterText(_field('Calories (kcal)'), kcal);
  await t.enterText(_field('Protein (g)'), protein);
  await t.enterText(_field('Carbs (g)'), carbs);
  await t.enterText(_field('Fat (g)'), fat);
}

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
    await t.enterText(_field('Nume'), 'Baton');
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
    expect(
      _error(t, 'Fat (g)'),
      "Protein, carbs and fat together can't exceed 100 g per 100 g.",
    );
  });

  testWidgets('formNeedsBothPortionFields', (t) async {
    final api = await _open(t);
    await _fill(t);
    await t.enterText(_field('Portion name (optional)'), 'bar');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(_error(t, 'Grams per portion'), isNotNull);

    await t.enterText(_field('Portion name (optional)'), '');
    await t.enterText(_field('Grams per portion'), '50');
    await _save(t);
    expect(api.count('POST', '/foods'), 0);
    expect(_error(t, 'Portion name (optional)'), isNotNull);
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
    expect(t.widget<TextFormField>(_field('Name')).controller!.text, 'Oats');
    expect(
      t.widget<TextFormField>(_field('Fibre (g, optional)')).controller!.text,
      '10.6',
    );
    expect(
      t.widget<TextFormField>(_field('Grams per portion')).controller!.text,
      '80.5',
    );
    await t.enterText(_field('Name'), 'Oats 2');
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
      expect(top('Portion name (optional)'), top('Grams per portion'));
      expect(top('Calories (kcal)'), top('Protein (g)'));
      expect(top('Carbs (g)'), top('Fat (g)'));
    });
  }
}
