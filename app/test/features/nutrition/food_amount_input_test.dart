import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_amount_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester t, {
  String? portionName,
  double? portionG,
  bool inPortions = false,
  String amountText = '100',
  String? errorText,
  List<String>? amounts,
  List<bool>? units,
}) => t.pumpWidget(
  MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: FoodAmountInput(
        amountText: amountText,
        inPortions: inPortions,
        portionName: portionName,
        portionG: portionG,
        errorText: errorText,
        onAmountChanged: (v) => amounts?.add(v),
        onUnitChanged: (v) => units?.add(v),
      ),
    ),
  ),
);

void main() {
  testWidgets('toggleOnlyWithPortion', (t) async {
    await _pump(t);
    expect(find.byType(SegmentedButton<bool>), findsNothing);
    await _pump(t, portionName: 'bowl', portionG: 40);
    expect(find.byType(SegmentedButton<bool>), findsOneWidget);
    expect(find.text('bowl'), findsOneWidget);
  });

  testWidgets('switchingUnitKeepsText', (t) async {
    final amounts = <String>[];
    final units = <bool>[];
    await _pump(
      t,
      portionName: 'bowl',
      portionG: 40,
      amountText: '2,5',
      amounts: amounts,
      units: units,
    );
    await t.tap(find.text('bowl'));
    await t.pumpAndSettle();
    expect(units, [true]);
    expect(amounts, isEmpty);
    expect(find.text('2,5'), findsOneWidget);
  });

  testWidgets('showsError', (t) async {
    await _pump(t, errorText: 'Too much');
    expect(find.text('Too much'), findsOneWidget);
  });

  testWidgets('emptyErrorMarksFieldWithoutText', (t) async {
    InputDecoration decoration() =>
        t.widget<InputDecorator>(find.byType(InputDecorator)).decoration;
    Finder texts() => find.descendant(
      of: find.byType(FoodAmountInput),
      matching: find.byType(Text),
    );

    await _pump(t);
    expect(decoration().error, isNull);
    expect(texts(), findsNothing);

    await _pump(t, errorText: '');
    expect(decoration().error, isNotNull);
    expect(texts(), findsNothing);
  });

  testWidgets('decimalCommaPassesRawText', (t) async {
    final amounts = <String>[];
    await _pump(t, amounts: amounts);
    await t.enterText(find.byType(TextField), '12,5');
    await t.pump();
    expect(amounts.last, '12,5');
  });
}
