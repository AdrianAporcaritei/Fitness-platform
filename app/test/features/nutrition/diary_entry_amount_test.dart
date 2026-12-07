import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_extra_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../support/fixtures.dart';

DiaryEntry _recipe(num servings) => DiaryEntry.fromJson(
  diaryEntryJson(
    kind: 'RECIPE',
    foodId: null,
    recipeId: 'r1',
    quantityG: null,
    servings: servings,
  ),
);

DiaryEntry _portions(num count) => DiaryEntry.fromJson(
  diaryEntryJson(quantityG: 50 * count, portionCount: count),
);

Future<List<String>> _labels(WidgetTester t, String locale) async {
  late List<String> out;
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          final n = NumberFormat.decimalPattern(locale);
          out = [
            diaryEntryAmount(l, n, _recipe(1)),
            diaryEntryAmount(l, n, _recipe(2)),
            diaryEntryAmount(l, n, _portions(1)),
            diaryEntryAmount(l, n, _portions(2)),
          ];
          return const SizedBox();
        },
      ),
    ),
  );
  return out;
}

void main() {
  testWidgets('amountLabelsUseEnglishPlurals', (t) async {
    expect(await _labels(t, 'en'), [
      '1 serving',
      '2 servings',
      '1 portion · 50 g',
      '2 portions · 100 g',
    ]);
  });

  testWidgets('amountLabelsUseRomanianPlurals', (t) async {
    expect(await _labels(t, 'ro'), [
      '1 porție de rețetă',
      '2 porții de rețetă',
      '1 porție · 50 g',
      '2 porții · 100 g',
    ]);
  });
}
