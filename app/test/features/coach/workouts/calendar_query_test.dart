import 'package:ana_fit_lab/features/coach/workouts/calendar/calendar_dates.dart';
import 'package:ana_fit_lab/features/coach/workouts/calendar/calendar_query.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 10, 11);

void main() {
  test('defaults to week, today, no client', () {
    final q = CalendarQuery.fromUri(
      Uri.parse('/coach/workouts/calendar'),
      _today,
    );
    expect(q.view, CalendarView.week);
    expect(q.date, _today);
    expect(q.clientId, isNull);
  });

  test('round-trips through the URI', () {
    final q = CalendarQuery.fromUri(
      Uri.parse(
        '/coach/workouts/calendar?view=month&date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      ),
      _today,
    );
    expect(q.view, CalendarView.month);
    expect(q.date, DateTime(2026, 11, 4));
    expect(q.clientId, '11111111-1111-4111-8111-111111111111');
    expect(CalendarQuery.fromUri(q.toUri(), _today), q);
  });

  test('toUri omits the default view but writes the date', () {
    final uri = CalendarQuery(
      view: CalendarView.week,
      date: DateTime(2026, 11, 4),
    ).toUri();
    expect(uri.path, '/coach/workouts/calendar');
    expect(uri.queryParameters, {'date': '2026-11-04'});
  });

  test('invalid values fall back', () {
    final q = CalendarQuery.fromUri(Uri.parse('/x?view=year&date=bad'), _today);
    expect(q.view, CalendarView.week);
    expect(q.date, _today);
  });

  test('previous and next', () {
    final w = CalendarQuery(
      view: CalendarView.week,
      date: DateTime(2026, 11, 4),
    );
    expect(w.next().date, DateTime(2026, 11, 11));
    expect(w.previous().date, DateTime(2026, 10, 28));
    final m = CalendarQuery(
      view: CalendarView.month,
      date: DateTime(2026, 1, 31),
    );
    expect(m.next().date, DateTime(2026, 2, 1));
    expect(m.previous().date, DateTime(2025, 12, 1));
  });

  test('range', () {
    final w = CalendarQuery(
      view: CalendarView.week,
      date: DateTime(2026, 11, 4),
    );
    expect(w.range, (from: DateTime(2026, 11, 2), to: DateTime(2026, 11, 8)));
    final m = CalendarQuery(
      view: CalendarView.month,
      date: DateTime(2026, 11, 4),
    );
    final grid = monthGrid(DateTime(2026, 11, 4));
    expect(m.range, (from: grid.first, to: grid.last));
  });

  test('withClient keeps the view and date, null removes the client', () {
    final q = CalendarQuery(
      view: CalendarView.month,
      date: DateTime(2026, 11, 4),
      clientId: 'a',
    );
    final b = q.withClient('b');
    expect(b.view, CalendarView.month);
    expect(b.date, DateTime(2026, 11, 4));
    expect(b.clientId, 'b');
    expect(q.withClient(null).clientId, isNull);
  });

  test('a client that is not UUID-shaped falls back to all clients', () {
    for (final bad in ['abc', 'c1', '1234', "' or 1=1"]) {
      final q = CalendarQuery.fromUri(
        Uri(path: '/coach/workouts/calendar', queryParameters: {'client': bad}),
        _today,
      );
      expect(q.clientId, isNull, reason: bad);
    }
    const id = '3f2504e0-4f89-41d3-9a0c-0305e82c3301';
    final ok = CalendarQuery.fromUri(
      Uri.parse('/coach/workouts/calendar?client=$id'),
      _today,
    );
    expect(ok.clientId, id);
  });
}
