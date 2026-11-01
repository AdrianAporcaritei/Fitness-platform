import 'package:flutter_test/flutter_test.dart';
import 'package:ana_fit_lab/features/coach/workouts/calendar/calendar_layout.dart';

typedef B = ({int start, int end});

void main() {
  test('parseHhMm', () {
    expect(parseHhMm('18:00'), 1080);
    expect(parseHhMm('9:5'), isNull);
    expect(parseHhMm('24:00'), isNull);
    expect(parseHhMm(null), isNull);
  });

  test('formatHhMm', () {
    expect(formatHhMm(0), '00:00');
    expect(formatHhMm(1440), '24:00');
  });

  test('timeRange', () {
    expect(timeRange(1080, 60), '18:00–19:00');
    expect(timeRange(1380, 60), '23:00–24:00');
  });

  test('endsByMidnight', () {
    expect(endsByMidnight(1380, 60), isTrue);
    expect(endsByMidnight(1410, 60), isFalse);
  });

  test('blockBox', () {
    final b = blockBox(1080, 60);
    expect(b.top, 864);
    expect(b.height, 48);
    expect(blockBox(600, 15).height, 24);
  });

  group('assignLanes', () {
    test('empty and single', () {
      expect(assignLanes([]), isEmpty);
      expect(assignLanes([(start: 60, end: 120)]), [(lane: 0, laneCount: 1)]);
    });

    test('identical blocks keep input order in lanes', () {
      expect(
        assignLanes([
          (start: 60, end: 120),
          (start: 60, end: 120),
          (start: 60, end: 120),
        ]),
        [
          (lane: 0, laneCount: 3),
          (lane: 1, laneCount: 3),
          (lane: 2, laneCount: 3),
        ],
      );
    });

    test('a long block keeps the cluster open for a later one', () {
      expect(
        assignLanes([
          (start: 0, end: 300),
          (start: 60, end: 120),
          (start: 200, end: 250),
        ]),
        [
          (lane: 0, laneCount: 2),
          (lane: 1, laneCount: 2),
          (lane: 1, laneCount: 2),
        ],
      );
    });

    test('two overlapping', () {
      expect(assignLanes([(start: 60, end: 120), (start: 90, end: 150)]), [
        (lane: 0, laneCount: 2),
        (lane: 1, laneCount: 2),
      ]);
    });

    test('back-to-back do not overlap', () {
      expect(
        assignLanes([(start: 1080, end: 1140), (start: 1140, end: 1200)]),
        [(lane: 0, laneCount: 1), (lane: 0, laneCount: 1)],
      );
    });

    test('three-way chain', () {
      expect(
        assignLanes([
          (start: 540, end: 660),
          (start: 600, end: 720),
          (start: 660, end: 780),
        ]),
        [
          (lane: 0, laneCount: 2),
          (lane: 1, laneCount: 2),
          (lane: 0, laneCount: 2),
        ],
      );
    });

    test('separate clusters keep own laneCount', () {
      expect(
        assignLanes([
          (start: 60, end: 120),
          (start: 90, end: 150),
          (start: 300, end: 360),
        ]),
        [
          (lane: 0, laneCount: 2),
          (lane: 1, laneCount: 2),
          (lane: 0, laneCount: 1),
        ],
      );
    });

    test('preserves input order when unsorted', () {
      expect(
        assignLanes([
          (start: 300, end: 360),
          (start: 90, end: 150),
          (start: 60, end: 120),
        ]),
        [
          (lane: 0, laneCount: 1),
          (lane: 1, laneCount: 2),
          (lane: 0, laneCount: 2),
        ],
      );
    });
  });

  test('initialScrollMinute', () {
    expect(initialScrollMinute([]), 360);
    expect(initialScrollMinute([600]), 360);
    expect(initialScrollMinute([330, 600]), 330);
  });
}
