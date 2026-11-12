import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import 'progress_metrics.dart';

String metricLabel(AppLocalizations l, ProgressMetric m) => switch (m) {
  ProgressMetric.weight => l.progressMetricWeight,
  ProgressMetric.bodyFat => l.progressMetricBodyFat,
  ProgressMetric.fatMass => l.progressMetricFatMass,
  ProgressMetric.musclePct => l.progressMetricMusclePct,
  ProgressMetric.muscleMass => l.progressMetricMuscleMass,
  ProgressMetric.waist => l.progressMetricWaist,
  ProgressMetric.hips => l.progressMetricHips,
  ProgressMetric.chest => l.progressMetricChest,
  ProgressMetric.arm => l.progressMetricArm,
  ProgressMetric.thigh => l.progressMetricThigh,
};

/// The short label of the range control ("6M").
String rangeLabel(AppLocalizations l, ProgressRange r) => switch (r) {
  ProgressRange.threeMonths => l.progressRange3m,
  ProgressRange.sixMonths => l.progressRange6m,
  ProgressRange.oneYear => l.progressRange1y,
  ProgressRange.all => l.progressRangeAll,
};

/// The range in words, for the change summary ("6 months").
String rangeWords(AppLocalizations l, ProgressRange r) => switch (r) {
  ProgressRange.threeMonths => l.progressRangeWords3m,
  ProgressRange.sixMonths => l.progressRangeWords6m,
  ProgressRange.oneYear => l.progressRangeWords1y,
  ProgressRange.all => l.progressRangeWordsAll,
};

/// Numbers in the app's locale ("72,4" in Romanian), at most two decimals.
NumberFormat progressNumber(BuildContext context) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
      ..maximumFractionDigits = 2;

/// "72.4 kg".
String formatValue(NumberFormat number, double value, ProgressMetric m) =>
    '${number.format(value)} ${m.unit}';

/// "−1.6 kg" / "+0.5 cm" (Unicode minus); no sign when it rounds to zero.
String formatChange(NumberFormat number, double change, ProgressMetric m) {
  final rounded = (change * 100).round() / 100;
  final sign = rounded < 0
      ? '−'
      : rounded > 0
      ? '+'
      : '';
  return '$sign${formatValue(number, rounded.abs(), m)}';
}
