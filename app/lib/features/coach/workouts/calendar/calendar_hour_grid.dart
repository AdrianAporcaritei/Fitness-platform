import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'booking_tile.dart';
import 'calendar_dates.dart';
import 'calendar_layout.dart';

const _timeColumnWidth = 52.0;

// Height taken by the app bar, filters, header and strip above the scrolling
// body; the body gets the rest of the window, kept between these bounds.
const _reservedChrome = 320.0;
const _minGridHeight = 320.0;
const _maxGridHeight = 720.0;

/// Week as an hour grid: a header and an "Any time" strip for untimed
/// bookings above a scrollable 24-hour body where timed bookings are blocks.
/// [days] is seven days when wide, one when narrow.
class CalendarHourGrid extends StatefulWidget {
  const CalendarHourGrid({
    super.key,
    required this.days,
    required this.byDay,
    required this.today,
    required this.now,
    required this.onOpen,
    required this.onSlotTap,
  });

  final List<DateTime> days;
  final Map<DateTime, List<CalendarEntry>> byDay;
  final DateTime today;
  final DateTime now;
  final void Function(CalendarEntry) onOpen;

  /// An empty hour (minute of day) or, with null, an empty "Any time" cell.
  final void Function(DateTime day, int? startMinute) onSlotTap;

  @override
  State<CalendarHourGrid> createState() => _CalendarHourGridState();
}

bool _isTimed(CalendarEntry e) =>
    parseHhMm(e.startTime) != null && e.durationMinutes != null;

class _CalendarHourGridState extends State<CalendarHourGrid> {
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _offset(),
  );

  double _offset() {
    final starts = [
      for (final d in widget.days)
        for (final e in widget.byDay[d] ?? const <CalendarEntry>[])
          if (_isTimed(e)) parseHhMm(e.startTime)!,
    ];
    return initialScrollMinute(starts) / 60 * hourHeight;
  }

  @override
  void didUpdateWidget(CalendarHourGrid old) {
    super.didUpdateWidget(old);
    if (old.days.first != widget.days.first && _scroll.hasClients) {
      _scroll.jumpTo(_offset().clamp(0, _scroll.position.maxScrollExtent));
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _row(Widget leading, List<Widget> cells) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(width: _timeColumnWidth, child: leading),
      for (final c in cells) Expanded(child: c),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final days = widget.days;
    final viewport = (MediaQuery.sizeOf(context).height - _reservedChrome)
        .clamp(_minGridHeight, _maxGridHeight);
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      child: Column(
        children: [
          if (days.length > 1)
            IntrinsicHeight(
              child: _row(const SizedBox.shrink(), [
                for (final d in days)
                  _DayHeader(
                    day: d,
                    locale: locale,
                    isToday: d == widget.today,
                  ),
              ]),
            ),
          IntrinsicHeight(
            child: _row(
              Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  l.calendarAnyTime,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTokens.textMuted,
                  ),
                ),
              ),
              [
                for (final d in days)
                  _AnyTimeCell(
                    key: Key('anytime-${isoDate(d)}'),
                    entries: [
                      for (final e
                          in widget.byDay[d] ?? const <CalendarEntry>[])
                        if (!_isTimed(e)) e,
                    ],
                    onOpen: widget.onOpen,
                    onTap: () => widget.onSlotTap(d, null),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTokens.border),
          SizedBox(
            height: viewport,
            child: SingleChildScrollView(
              key: const Key('grid-scroll'),
              controller: _scroll,
              child: SizedBox(
                height: 24 * hourHeight,
                child: _row(const _HourLabels(), [
                  for (final d in days)
                    _DayColumn(
                      key: Key('day-${isoDate(d)}'),
                      day: d,
                      entries: [
                        for (final e
                            in widget.byDay[d] ?? const <CalendarEntry>[])
                          if (_isTimed(e)) e,
                      ],
                      nowMinute: d == widget.today
                          ? widget.now.hour * 60 + widget.now.minute
                          : null,
                      onOpen: widget.onOpen,
                      onSlotTap: (minute) => widget.onSlotTap(d, minute),
                    ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.locale,
    required this.isToday,
  });

  final DateTime day;
  final String locale;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Text(
            DateFormat.E(locale).format(day),
            style: theme.bodySmall?.copyWith(color: AppTokens.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.day}',
            style: theme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isToday ? AppTokens.accent : AppTokens.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnyTimeCell extends StatelessWidget {
  const _AnyTimeCell({
    super.key,
    required this.entries,
    required this.onOpen,
    required this.onTap,
  });

  final List<CalendarEntry> entries;
  final void Function(CalendarEntry) onOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppTokens.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in entries)
            BookingTile(
              entry: e,
              compact: true,
              showStatus: true,
              onTap: () => onOpen(e),
            ),
        ],
      ),
    ),
  );
}

class _HourLabels extends StatelessWidget {
  const _HourLabels();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (var h = 0; h < 24; h++)
        Positioned(
          top: h * hourHeight + 2,
          left: 0,
          right: 6,
          child: Text(
            formatHhMm(h * 60),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, color: AppTokens.textMuted),
          ),
        ),
    ],
  );
}

class _HourLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppTokens.border;
    for (var h = 0; h < 24; h++) {
      final y = h * hourHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    canvas.drawLine(const Offset(0, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_HourLines old) => false;
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    super.key,
    required this.day,
    required this.entries,
    required this.nowMinute,
    required this.onOpen,
    required this.onSlotTap,
  });

  final DateTime day;
  final List<CalendarEntry> entries;
  final int? nowMinute;
  final void Function(CalendarEntry) onOpen;
  final void Function(int minute) onSlotTap;

  @override
  Widget build(BuildContext context) {
    final starts = [for (final e in entries) parseHhMm(e.startTime)!];
    final lanes = assignLanes([
      for (var i = 0; i < entries.length; i++)
        (start: starts[i], end: starts[i] + entries[i].durationMinutes!),
    ]);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) =>
              onSlotTap((d.localPosition.dy ~/ hourHeight).clamp(0, 23) * 60),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _HourLines())),
              for (var i = 0; i < entries.length; i++)
                Positioned(
                  left: lanes[i].lane * width / lanes[i].laneCount,
                  width: width / lanes[i].laneCount,
                  top: blockBox(starts[i], entries[i].durationMinutes!).top,
                  height: blockBox(
                    starts[i],
                    entries[i].durationMinutes!,
                  ).height,
                  child: BookingTile(
                    key: Key('block-${entries[i].id}'),
                    entry: entries[i],
                    compact: false,
                    blockHeight: blockBox(
                      starts[i],
                      entries[i].durationMinutes!,
                    ).height,
                    onTap: () => onOpen(entries[i]),
                  ),
                ),
              if (nowMinute != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: nowMinute! / 60 * hourHeight - 1,
                  height: 2,
                  child: const IgnorePointer(
                    child: ColoredBox(color: AppTokens.accent),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
