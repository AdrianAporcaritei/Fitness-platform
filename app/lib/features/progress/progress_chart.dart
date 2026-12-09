import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/text_styles.dart';
import 'progress_labels.dart';
import 'progress_metrics.dart';

/// A line chart of [points] (at least two, ascending by day): x is the day,
/// tapping a point shows its date and value.
class ProgressChart extends StatelessWidget {
  const ProgressChart({super.key, required this.points, required this.metric});

  final List<MetricPoint> points;
  final ProgressMetric metric;

  /// Whole days from [from] to [to], immune to daylight-saving shifts.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final axisStyle = textTheme.labelSmall!.subtle;
    final locale = Localizations.localeOf(context).toString();
    final number = progressNumber(context);
    final axisNumber = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;
    final shortDate = DateFormat.MMMd(locale);
    final longDate = DateFormat.yMMMd(locale);

    final first = points.first.day;
    DateTime dayAt(double x) =>
        DateTime(first.year, first.month, first.day + x.round());
    final spots = [
      for (final p in points)
        FlSpot(_daysBetween(first, p.day).toDouble(), p.value),
    ];
    final span = spots.last.x;
    final values = points.map((p) => p.value);
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final pad = math.max((high - low) * 0.15, 0.5);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: span,
        minY: low - pad,
        maxY: high + pad,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: AppTokens.border, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(axisNumber.format(value), style: axisStyle),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: math.max(1, (span / 3).ceilToDouble()),
              maxIncluded: false,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(shortDate.format(dayAt(value)), style: axisStyle),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppTokens.surface3,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touched) => [
              for (final s in touched)
                LineTooltipItem(
                  '${longDate.format(dayAt(s.x))}\n'
                  '${formatValue(number, s.y, metric)}',
                  textTheme.labelMedium!,
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: AppTokens.accent,
            barWidth: 2,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}
