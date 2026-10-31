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
    for (final d in [DateTime(2026, 3, 29), DateTime(2026, 10, 25)]) {
      final grid = monthGrid(d);
      for (var i = 1; i < grid.length; i++) {
        expect(
          grid[i],
          DateTime(grid[i - 1].year, grid[i - 1].month, grid[i - 1].day + 1),
        );
        expect(grid[i].hour, 0);
      }
    }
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
