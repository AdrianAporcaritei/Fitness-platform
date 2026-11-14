import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';

/// Nutrition numbers in the app's locale ("12,8" in Romanian), 0-1 decimals.
NumberFormat nutritionNumber(BuildContext context) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;

/// "P 12.8g C 15.9g F 8.6g Fib 2.7g" (Romanian: "G" for fat); the fibre part
/// is left out when [fibre] is null.
String macroLine(
  AppLocalizations l,
  NumberFormat n, {
  required double protein,
  required double carbs,
  required double fat,
  double? fibre,
}) {
  final parts = [
    '${l.macroP} ${n.format(protein)}g',
    '${l.macroC} ${n.format(carbs)}g',
    '${l.macroF} ${n.format(fat)}g',
    if (fibre != null) '${l.macroFib} ${n.format(fibre)}g',
  ];
  return parts.join(' ');
}

/// "1 bar = 50 g". The name is shown as its owner typed it.
String portionLabel(NumberFormat n, String name, double grams) =>
    '1 $name = ${n.format(grams)} g';
