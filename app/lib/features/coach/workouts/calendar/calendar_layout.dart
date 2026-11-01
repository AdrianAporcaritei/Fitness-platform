import 'dart:math';

// Time helpers and hour-grid layout maths for the calendar. Pure Dart; times
// are minutes since midnight (client wall-clock, no timezone).

const hourHeight = 48.0;
const minBlockHeight = 24.0;
const defaultDurationMinutes = 60;
const durationChoices = [30, 45, 60, 75, 90, 120];

final _hhMm = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

/// Minutes since midnight for `HH:mm`; null when null or malformed.
int? parseHhMm(String? s) {
  if (s == null) return null;
  final m = _hhMm.firstMatch(s);
  if (m == null) return null;
  return int.parse(m[1]!) * 60 + int.parse(m[2]!);
}

/// `HH:mm`; 1440 is `24:00`.
String formatHhMm(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:'
    '${(minute % 60).toString().padLeft(2, '0')}';

/// `18:00–19:00` (en dash).
String timeRange(int start, int duration) =>
    '${formatHhMm(start)}–${formatHhMm(start + duration)}';

/// A booking must end by 24:00 (ending exactly then is allowed).
bool endsByMidnight(int start, int duration) => start + duration <= 1440;

/// Vertical position and height of a block in the hour grid.
({double top, double height}) blockBox(int start, int duration) => (
  top: start / 60 * hourHeight,
  height: max(duration / 60 * hourHeight, minBlockHeight),
);

typedef LaneSlot = ({int lane, int laneCount});

/// Side-by-side lanes for overlapping blocks, in input order. Blocks that
/// overlap (transitively) form a cluster; within it, blocks sorted by start
/// then end take the first lane whose last end is <= their start. `laneCount`
/// is the number of lanes the cluster uses.
List<LaneSlot> assignLanes(List<({int start, int end})> blocks) {
  final order = List<int>.generate(blocks.length, (i) => i)
    ..sort((a, b) {
      final c = blocks[a].start.compareTo(blocks[b].start);
      if (c != 0) return c;
      final e = blocks[a].end.compareTo(blocks[b].end);
      return e != 0 ? e : a.compareTo(b); // keep server order for identical
    });
  final lanes = List<int>.filled(blocks.length, 0);
  final counts = List<int>.filled(blocks.length, 1);

  var cluster = <int>[];
  var laneEnds = <int>[];
  var clusterEnd = 0;

  void flush() {
    for (final i in cluster) {
      counts[i] = laneEnds.length;
    }
    cluster = [];
    laneEnds = [];
  }

  for (final i in order) {
    final b = blocks[i];
    if (cluster.isNotEmpty && b.start >= clusterEnd) flush();
    var lane = laneEnds.indexWhere((end) => end <= b.start);
    if (lane == -1) {
      laneEnds.add(b.end);
      lane = laneEnds.length - 1;
    } else {
      laneEnds[lane] = b.end;
    }
    lanes[i] = lane;
    cluster.add(i);
    clusterEnd = cluster.length == 1 ? b.end : max(clusterEnd, b.end);
  }
  flush();

  return [
    for (var i = 0; i < blocks.length; i++)
      (lane: lanes[i], laneCount: counts[i]),
  ];
}

/// Minute the grid scrolls to: 06:00, or the earliest start if earlier.
int initialScrollMinute(Iterable<int> starts) =>
    starts.fold(360, (m, s) => min(m, s));
