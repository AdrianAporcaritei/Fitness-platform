import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:ana_fit_lab/features/overview/overview_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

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
    comparedOn: DateTime(2026, 11, 9),
  );

  test('weightLoss', () {
    expect(weightChangeText(weight(-1.6), l), '−1.6 kg since Nov 9');
  });

  test('weightGain', () {
    expect(weightChangeText(weight(0.4), l), '+0.4 kg since Nov 9');
  });

  test('pluralsOfSetsAndExtras', () {
    expect(
      exerciseLineText(line('Deadlift', 1, null, null), l),
      'Deadlift · 1 set',
    );
    expect(l.overviewExtras(1, '80'), 'Extras · 1 item · 80 kcal');
    expect(l.overviewExtras(2, '80'), 'Extras · 2 items · 80 kcal');
    final ro = lookupAppLocalizations(const Locale('ro'));
    expect(ro.overviewSets(1), '1 serie');
    expect(ro.overviewSets(3), '3 serii');
    expect(ro.overviewSets(20), '20 de serii');
    expect(ro.overviewExtras(1, '80'), 'Extra · 1 aliment · 80 kcal');
    expect(ro.overviewExtras(3, '80'), 'Extra · 3 alimente · 80 kcal');
    expect(ro.overviewExtras(20, '80'), 'Extra · 20 de alimente · 80 kcal');
  });

  test('onTargetBoundaries', () {
    expect(onTarget(1800, 2000), OnTarget.onTarget);
    expect(onTarget(2200, 2000), OnTarget.onTarget);
    expect(onTarget(1799, 2000), OnTarget.off);
    expect(onTarget(2201, 2000), OnTarget.off);
    expect(onTarget(1500, null), OnTarget.none);
  });
}
