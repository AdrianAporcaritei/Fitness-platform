import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_scope_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester t, {
  required List<FoodListScope> options,
  FoodListScope value = FoodListScope.mine,
  ValueChanged<FoodListScope>? onChanged,
  String locale = 'en',
  double width = 1000,
}) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FoodScopeFilter(
          value: value,
          options: options,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('showsGivenOptions', (t) async {
    await _pump(t, options: [FoodListScope.mine, FoodListScope.valueLibrary]);
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('tapCallsOnChanged', (t) async {
    FoodListScope? picked;
    await _pump(
      t,
      options: [FoodListScope.mine, FoodListScope.valueLibrary],
      onChanged: (s) => picked = s,
    );
    await t.tap(find.text('Library'));
    await t.pump();
    expect(picked, FoodListScope.valueLibrary);
  });

  testWidgets('fitsAt390InRomanian', (t) async {
    await _pump(
      t,
      options: [
        FoodListScope.all,
        FoodListScope.mine,
        FoodListScope.valueLibrary,
      ],
      value: FoodListScope.all,
      locale: 'ro',
      width: 390,
    );
    expect(t.takeException(), isNull);
    expect(find.text('Toate'), findsOneWidget);
    expect(find.text('Ale mele'), findsOneWidget);
    expect(find.text('Bibliotecă'), findsOneWidget);
  });
}
