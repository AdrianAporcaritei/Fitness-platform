import 'package:ana_fit_lab/features/nutrition/client_plans/amount_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'client_meal_day_support.dart';

Future<void> _open(WidgetTester t, Future<void> Function(BuildContext) open) =>
    pumpMealDayWidget(
      t,
      Builder(
        builder: (context) =>
            TextButton(onPressed: () => open(context), child: const Text('Go')),
      ),
    ).then((_) async {
      await t.tap(find.text('Go'));
      await t.pumpAndSettle();
    });

void main() {
  testWidgets('foodAmountDefaultsToOnePortionWhenTheFoodHasOne', (t) async {
    ({double? quantityG, double? portionCount})? result;
    await _open(t, (c) async {
      result = await showFoodAmountDialog(
        c,
        foodName: 'Oats',
        portionName: 'bowl',
        portionG: 40,
      );
    });
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(result?.portionCount, 1);
    expect(result?.quantityG, isNull);
  });

  testWidgets('foodAmountDefaultsTo100gAndRejectsOutOfRange', (t) async {
    ({double? quantityG, double? portionCount})? result;
    await _open(t, (c) async {
      result = await showFoodAmountDialog(c, foodName: 'Oats');
    });
    await t.enterText(find.byType(TextField), '0');
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(find.text('This value is out of the allowed range.'), findsOne);
    await t.enterText(find.byType(TextField), '100');
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(result?.quantityG, 100);
  });

  testWidgets('servingsDefaultsToOneAndAcceptsComma', (t) async {
    double? result;
    await _open(t, (c) async => result = await showServingsDialog(c));
    expect(find.widgetWithText(TextField, '1'), findsOneWidget);
    await t.enterText(find.byType(TextField), '2,5');
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(result, 2.5);
  });

  testWidgets('servingsOutOfRangeIsRejected', (t) async {
    double? result = -1;
    await _open(t, (c) async => result = await showServingsDialog(c));
    await t.enterText(find.byType(TextField), '21');
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    expect(find.text('This value is out of the allowed range.'), findsOne);
    expect(result, -1);
  });
}
