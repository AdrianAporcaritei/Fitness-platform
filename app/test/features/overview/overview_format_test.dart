import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:ana_fit_lab/features/overview/overview_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  ExerciseLine line(String n, int sets, int? reps, num? kg) =>
      ExerciseLine(name: n, sets: sets, reps: reps, kg: kg);

  test('uniformLine', () {
    expect(
      exerciseLineText(line('Back squat', 4, 6, 90), l),
      'Back squat · 4 × 6 · 90 kg',
    );
  });

  test('noKgLine', () {
    expect(exerciseLineText(line('Plank', 3, 12, null), l), 'Plank · 3 × 12');
  });

  test('mixedLine', () {
    expect(
      exerciseLineText(line('Deadlift', 4, null, null), l),
      'Deadlift · 4 sets',
    );
  });

  OverviewWeight weight(num? change) => OverviewWeight(
    kg: 80,
    measuredOn: DateTime(2026, 12, 9),
    changeKg: change,
    comparedOn: null,
  );

  test('weightLoss', () {
    expect(weightChangeText(weight(-1.6), l), '−1.6 kg in 30 days');
  });

  test('weightGain', () {
    expect(weightChangeText(weight(0.4), l), '+0.4 kg in 30 days');
  });

  test('onTargetBoundaries', () {
    expect(onTarget(1800, 2000), OnTarget.onTarget);
    expect(onTarget(2200, 2000), OnTarget.onTarget);
    expect(onTarget(1799, 2000), OnTarget.off);
    expect(onTarget(2201, 2000), OnTarget.off);
    expect(onTarget(1500, null), OnTarget.none);
  });
}
