import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/features/nutrition/client_plans/day_summary_card.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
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

  const target = DayTarget(kcal: 2100, proteinG: 150, carbsG: 250, fatG: 70);

  testWidgets('withTargetShowsRatios', (t) async {
    await pumpMealDayWidget(
      t,
      DaySummaryCard(totals: _n(1850, 120, 200, 60, 10), target: target),
    );
    expect(find.text('1850 / 2100'), findsOneWidget);
    expect(find.text('120 / 150 g'), findsOneWidget);
    expect(_bar(t, 'summary-bar-kcal'), closeTo(1850 / 2100, 1e-9));
    expect(_bar(t, 'summary-bar-protein'), closeTo(0.8, 1e-9));
    expect(find.text('10 g'), findsOneWidget); // fibre unchanged
  });

  testWidgets('overTargetUsesErrorColour', (t) async {
    await pumpMealDayWidget(
      t,
      DaySummaryCard(totals: _n(1850, 120, 260, 60, 10), target: target),
    );
    expect(_bar(t, 'summary-bar-carbs'), 1.0);
    expect(
      t.widget<Text>(find.text('260 / 250 g')).style?.color,
      AppTokens.errorText,
    );
    expect(
      t.widget<Text>(find.text('120 / 150 g')).style?.color,
      isNot(AppTokens.errorText),
    );
  });

  testWidgets('zeroTarget', (t) async {
    await pumpMealDayWidget(
      t,
      DaySummaryCard(
        totals: _n(1000, 100, 100, 10, 0),
        target: const DayTarget(
          kcal: 2000,
          proteinG: 150,
          carbsG: 250,
          fatG: 0,
        ),
      ),
    );
    expect(_bar(t, 'summary-bar-fat'), 1.0);
    expect(
      t
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('summary-bar-fat')),
          )
          .color,
      AppTokens.errorText,
    );
    expect(
      t.widget<Text>(find.text('10 / 0 g')).style?.color,
      AppTokens.errorText,
    );
  });

  testWidgets('romanianComma', (t) async {
    await pumpMealDayWidget(
      t,
      DaySummaryCard(totals: _n(1850, 120.5, 200, 60, 10), target: target),
      locale: 'ro',
    );
    expect(find.text('120,5 / 150 g'), findsOneWidget);
  });
}
