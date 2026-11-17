import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/features/nutrition/client_plans/day_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'client_meal_day_support.dart';

Nutrients _n(num kcal, num p, num c, num f, num fib) =>
    Nutrients(kcal: kcal, proteinG: p, carbsG: c, fatG: f, fibreG: fib);

double _bar(WidgetTester t, String key) =>
    t.widget<LinearProgressIndicator>(find.byKey(Key(key))).value!;

void main() {
  testWidgets('showsRoundedKcalAndGramsWithDecimalComma', (t) async {
    await pumpMealDayWidget(
      t,
      DaySummaryCard(totals: _n(1850.4, 12.8, 200, 60, 25.5)),
      locale: 'ro',
    );
    expect(find.text('1850'), findsOneWidget);
    expect(find.text('12,8 g'), findsOneWidget);
    expect(find.text('25,5 g'), findsOneWidget);
    expect(find.text('Proteine'), findsOneWidget);
    expect(find.text('Fibre'), findsOneWidget);
  });

  testWidgets('barsAreTheMacroKcalSplit', (t) async {
    // 100 g protein = 400, 200 g carbs = 800, 50 g fat = 450: total 1650.
    await pumpMealDayWidget(
      t,
      DaySummaryCard(totals: _n(1650, 100, 200, 50, 10)),
    );
    expect(_bar(t, 'summary-bar-protein'), closeTo(400 / 1650, 1e-9));
    expect(_bar(t, 'summary-bar-carbs'), closeTo(800 / 1650, 1e-9));
    expect(_bar(t, 'summary-bar-fat'), closeTo(450 / 1650, 1e-9));
  });

  testWidgets('allZeroHasEmptyBars', (t) async {
    await pumpMealDayWidget(t, DaySummaryCard(totals: _n(0, 0, 0, 0, 0)));
    expect(_bar(t, 'summary-bar-protein'), 0);
    expect(_bar(t, 'summary-bar-carbs'), 0);
    expect(_bar(t, 'summary-bar-fat'), 0);
    expect(find.text('0'), findsOneWidget);
  });
}
