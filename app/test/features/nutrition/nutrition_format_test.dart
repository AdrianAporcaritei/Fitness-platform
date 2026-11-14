import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/foods/nutrition_format.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

Future<AppLocalizations> _l(String locale) =>
    AppLocalizations.delegate.load(Locale(locale));

NumberFormat _n(String locale) => NumberFormat.decimalPattern(locale)
  ..minimumFractionDigits = 0
  ..maximumFractionDigits = 1;

void main() {
  test('formatsRomanianComma', () async {
    final line = macroLine(
      await _l('ro'),
      _n('ro'),
      protein: 12.8,
      carbs: 15.9,
      fat: 8.6,
      fibre: 2.7,
    );
    expect(line, 'P 12,8g C 15,9g G 8,6g Fib 2,7g');
  });

  test('formatsEnglish', () async {
    final line = macroLine(
      await _l('en'),
      _n('en'),
      protein: 12.8,
      carbs: 15.9,
      fat: 8.6,
      fibre: 2.7,
    );
    expect(line, 'P 12.8g C 15.9g F 8.6g Fib 2.7g');
  });

  test('omitsMissingFibre', () async {
    final line = macroLine(
      await _l('en'),
      _n('en'),
      protein: 12,
      carbs: 15.9,
      fat: 8.6,
    );
    expect(line, 'P 12g C 15.9g F 8.6g');
  });

  test('portionLabelFormat', () {
    expect(portionLabel(_n('en'), 'bar', 50), '1 bar = 50 g');
  });
}
