import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/progress/progress_metrics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

Measurement _m({
  String id = 'm',
  String measuredOn = '2026-11-03',
  double? weightKg,
  double? waistCm,
  String createdAt = '2026-11-03T08:00:00Z',
}) => Measurement.fromJson(
  measurementJson(
    id: id,
    measuredOn: measuredOn,
    weightKg: weightKg,
    waistCm: waistCm,
    createdAt: createdAt,
  ),
);

void main() {
  test('sameDayNewestWins', () {
    final series = seriesOf([
      _m(id: 'a', weightKg: 71.0, createdAt: '2026-11-03T08:00:00Z'),
      _m(id: 'b', weightKg: 72.0, createdAt: '2026-11-03T18:00:00Z'),
    ], ProgressMetric.weight);
    expect(series, hasLength(1));
    expect(series.single.value, 72.0);
    expect(series.single.day, DateTime(2026, 11, 3));
  });

  test('seriesSkipsMissingValues', () {
    final series = seriesOf([
      _m(id: 'a', measuredOn: '2026-11-02', weightKg: 70.0),
      _m(id: 'b', measuredOn: '2026-11-03', weightKg: null, waistCm: 80.0),
    ], ProgressMetric.weight);
    expect(series.map((p) => p.value), [70.0]);
  });

  test('seriesAscendingByDay', () {
    final series = seriesOf([
      _m(id: 'a', measuredOn: '2026-11-05', weightKg: 72.0),
      _m(id: 'b', measuredOn: '2026-11-02', weightKg: 70.0),
    ], ProgressMetric.weight);
    expect(series.map((p) => p.value), [70.0, 72.0]);
  });

  test('changeOfSeries', () {
    expect(
      changeOf([
        MetricPoint(DateTime(2026, 11, 1), 70.0),
        MetricPoint(DateTime(2026, 11, 2), 72.5),
      ]),
      2.5,
    );
    expect(changeOf([MetricPoint(DateTime(2026, 11, 1), 70.0)]), isNull);
    expect(changeOf([]), isNull);
  });

  test('units', () {
    expect(ProgressMetric.weight.unit, 'kg');
    expect(ProgressMetric.bodyFat.unit, '%');
    expect(ProgressMetric.thigh.unit, 'cm');
    expect(ProgressMetric.fatMass.unit, 'kg');
    expect(ProgressMetric.musclePct.unit, '%');
    expect(ProgressMetric.muscleMass.unit, 'kg');
  });

  test('rangeFrom', () {
    final today = DateTime(2026, 11, 30);
    expect(ProgressRange.threeMonths.from(today), DateTime(2026, 8, 30));
    expect(ProgressRange.sixMonths.from(today), DateTime(2026, 5, 30));
    expect(ProgressRange.oneYear.from(today), DateTime(2025, 11, 30));
    expect(ProgressRange.all.from(today), isNull);
    expect(
      ProgressRange.threeMonths.from(DateTime(2026, 5, 31)),
      DateTime(2026, 2, 28),
    );
  });
}
