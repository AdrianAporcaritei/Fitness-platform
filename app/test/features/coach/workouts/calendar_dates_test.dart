import 'package:ana_fit_lab/features/coach/workouts/calendar/calendar_dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('weekStart is the Monday of the week', () {
    expect(weekStart(DateTime(2026, 11, 4)), DateTime(2026, 11, 2));
    expect(weekStart(DateTime(2026, 11, 2)), DateTime(2026, 11, 2));
    expect(weekStart(DateTime(2026, 11, 8)), DateTime(2026, 11, 2));
    expect(weekStart(DateTime(2026, 11, 4, 18, 30)), DateTime(2026, 11, 2));
  });

  test('weekDays has seven days from Monday', () {
    final days = weekDays(DateTime(2026, 11, 4));
    expect(days.length, 7);
    expect(days.first, DateTime(2026, 11, 2));
    expect(days.last, DateTime(2026, 11, 8));
  });

  test('monthGrid has 42 days starting on the Monday of the 1st', () {
    final grid = monthGrid(DateTime(2026, 11, 15));
    expect(grid.length, 42);
    expect(grid.first, DateTime(2026, 10, 26));
    expect(grid.last, DateTime(2026, 12, 6));
    expect(monthGrid(DateTime(2027, 1, 1)).first, DateTime(2026, 12, 28));
    expect(monthGrid(DateTime(2026, 6, 1)).first, DateTime(2026, 6, 1));
  });

  test('grids stay on calendar days across DST changes', () {
    // Hard-coded dates: independent of the timezone the tests run in.
    void expectRun(DateTime anchor, List<DateTime> run) {
      final grid = monthGrid(anchor);
      final at = grid.indexOf(run.first);
      expect(at, isNonNegative);
      expect(grid.sublist(at, at + run.length), run);
      for (final d in grid) {
        expect(d.hour, 0);
      }
    }

    expectRun(DateTime(2026, 3, 29), [
      DateTime(2026, 3, 28),
      DateTime(2026, 3, 29),
      DateTime(2026, 3, 30),
    ]);
    expectRun(DateTime(2026, 10, 25), [
      DateTime(2026, 10, 24),
      DateTime(2026, 10, 25),
      DateTime(2026, 10, 26),
    ]);
  });

  test('isoDate and parseIsoDate', () {
    expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
    expect(parseIsoDate('2026-02-03'), DateTime(2026, 2, 3));
    expect(parseIsoDate('2026-02-30'), isNull);
    expect(parseIsoDate('x'), isNull);
  });

  test('addDays and dateOnly', () {
    expect(addDays(DateTime(2026, 10, 31), 2), DateTime(2026, 11, 2));
    expect(addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    expect(dateOnly(DateTime(2026, 11, 4, 13, 5)), DateTime(2026, 11, 4));
  });
}
