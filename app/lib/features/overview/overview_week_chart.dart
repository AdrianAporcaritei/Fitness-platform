import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../coach/workouts/calendar/calendar_dates.dart';
import 'overview_tiles.dart';

/// The week's eaten kcal: one bar per day (success / warning against that
/// day's target, neutral without one), a tick at the day's target, a dot under
/// days with a completed workout and the chosen day highlighted. Days up to
/// [today] are tappable and call [onPick]; later days stay empty.
class OverviewWeekChart extends StatelessWidget {
  const OverviewWeekChart({
    super.key,
    required this.week,
    required this.chosen,
    required this.today,
    required this.onPick,
  });

  final OverviewWeek week;
  final DateTime chosen;
  final DateTime today;
  final ValueChanged<DateTime> onPick;

  static const _barHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final scale = week.days.fold<num>(
      1,
      (m, d) => math.max(m, math.max(d.eatenKcal ?? 0, d.targetKcal ?? 0)),
    );
    return Row(
      children: [
        for (final d in week.days)
          Expanded(
            child: _Day(
              day: d,
              scale: scale * 1.1,
              chosen: dateOnly(d.date) == dateOnly(chosen),
              future: dateOnly(d.date).isAfter(dateOnly(today)),
              onPick: onPick,
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.scale,
    required this.chosen,
    required this.future,
    required this.onPick,
  });

  final OverviewWeekDay day;
  final num scale;
  final bool chosen;
  final bool future;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    final eaten = future ? null : (day.eatenKcal ?? 0);
    final target = future ? null : day.targetKcal;
    final label = DateFormat.MMMEd(locale).format(day.date);
    final radius = BorderRadius.circular(AppTokens.radiusSmall);
    return Semantics(
      label: eaten == null
          ? label
          : '$label: ${overviewKcal(context, eaten)} kcal',
      button: !future,
      selected: chosen,
      excludeSemantics: true,
      child: InkWell(
        key: Key('overview-bar-${isoDate(day.date)}'),
        borderRadius: radius,
        onTap: future ? null : () => onPick(day.date),
        child: Ink(
          decoration: BoxDecoration(
            color: chosen ? AppTokens.surface3 : null,
            borderRadius: radius,
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              SizedBox(
                height: OverviewWeekChart._barHeight,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BarPainter(
                    eaten: eaten == null ? 0 : eaten / scale,
                    target: target == null ? null : target / scale,
                    colour: eaten == null
                        ? AppTokens.surface3
                        : onTargetColour(eaten, target),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: day.workoutCompleted ? AppTokens.accent : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat.E(locale).format(day.date),
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: chosen ? text.labelSmall : text.labelSmall?.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bar of [eaten] and a tick at [target], both as fractions of the height.
class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.eaten,
    required this.target,
    required this.colour,
  });

  final double eaten;
  final double? target;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = math.min(size.width * 0.5, 28.0);
    final cx = size.width / 2;
    final h = eaten.clamp(0.0, 1.0) * size.height;
    if (h > 0) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(cx - barWidth / 2, size.height - h, barWidth, h),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = colour,
      );
    }
    final t = target;
    if (t != null) {
      final y = size.height - t.clamp(0.0, 1.0) * size.height;
      final half = math.min(size.width * 0.4, barWidth * 0.8);
      canvas.drawLine(
        Offset(cx - half, y),
        Offset(cx + half, y),
        Paint()
          ..color = AppTokens.textMuted
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.eaten != eaten || old.target != target || old.colour != colour;
}
