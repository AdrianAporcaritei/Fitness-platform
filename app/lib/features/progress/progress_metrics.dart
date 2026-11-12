import '../../core/api/generated/export.dart';

/// How far back the progress page looks.
enum ProgressRange {
  threeMonths,
  sixMonths,
  oneYear,
  all;

  /// The first day included, [today] minus 3 / 6 / 12 calendar months (the
  /// day is clamped to the end of a shorter month); null for [all].
  DateTime? from(DateTime today) {
    final months = switch (this) {
      threeMonths => 3,
      sixMonths => 6,
      oneYear => 12,
      all => null,
    };
    if (months == null) return null;
    final total = today.year * 12 + (today.month - 1) - months;
    final year = total ~/ 12;
    final month = total % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, today.day > lastDay ? lastDay : today.day);
  }
}

/// The ten values a measurement can carry, in display order.
enum ProgressMetric {
  weight('kg'),
  bodyFat('%'),
  fatMass('kg'),
  musclePct('%'),
  muscleMass('kg'),
  waist('cm'),
  hips('cm'),
  chest('cm'),
  arm('cm'),
  thigh('cm');

  const ProgressMetric(this.unit);

  final String unit;

  double? valueOf(Measurement m) => switch (this) {
    weight => m.weightKg,
    bodyFat => m.bodyFatPct,
    fatMass => m.fatMassKg,
    musclePct => m.musclePct,
    muscleMass => m.muscleMassKg,
    waist => m.waistCm,
    hips => m.hipsCm,
    chest => m.chestCm,
    arm => m.armCm,
    thigh => m.thighCm,
  }?.toDouble();
}

class MetricPoint {
  const MetricPoint(this.day, this.value);

  final DateTime day;
  final double value;
}

/// One point per day for [metric], ascending by day. When several entries of
/// a day have a value, the newest `createdAt` wins.
List<MetricPoint> seriesOf(List<Measurement> items, ProgressMetric metric) {
  final newest = <DateTime, Measurement>{};
  for (final m in items) {
    if (metric.valueOf(m) == null) continue;
    final day = DateTime(
      m.measuredOn.year,
      m.measuredOn.month,
      m.measuredOn.day,
    );
    final current = newest[day];
    if (current == null || m.createdAt.isAfter(current.createdAt)) {
      newest[day] = m;
    }
  }
  final days = newest.keys.toList()..sort();
  return [for (final d in days) MetricPoint(d, metric.valueOf(newest[d]!)!)];
}

/// Last value minus first; null with fewer than two points.
double? changeOf(List<MetricPoint> points) =>
    points.length < 2 ? null : points.last.value - points.first.value;
