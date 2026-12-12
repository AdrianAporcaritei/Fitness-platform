import 'package:ana_fit_lab/features/overview/overview_selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final wed = DateTime(2026, 12, 9);

  OverviewSelection start() => OverviewSelection(today: wed, chosen: wed);

  test('currentWeekOpensOnToday', () {
    final s = start();
    expect(s.chosen, wed);
    expect(s.weekStart, DateTime(2026, 12, 7));
  });

  test('previousWeekOpensOnSunday', () {
    expect(start().previousWeek().chosen, DateTime(2026, 12, 6));
  });

  test('nextWeekBackToTodaysWeekLandsOnToday', () {
    final back = start().previousWeek();
    expect(back.nextWeek().chosen, wed);
  });

  test('nextWeekInAnOlderWeekLandsOnThatSunday', () {
    final s = OverviewSelection(today: wed, chosen: DateTime(2026, 11, 25));
    expect(s.nextWeek().chosen, DateTime(2026, 12, 6));
  });

  test('cannotGoForwardInTodaysWeek', () {
    expect(start().canGoForward, isFalse);
    expect(start().previousWeek().canGoForward, isTrue);
  });

  test('pickIgnoresFutureDays', () {
    final s = start();
    expect(s.pick(DateTime(2026, 12, 10)).chosen, wed);
    expect(s.pick(DateTime(2026, 12, 8)).chosen, DateTime(2026, 12, 8));
  });

  test('weekStartIsMonday', () {
    final s = OverviewSelection(
      today: DateTime(2026, 12, 13),
      chosen: DateTime(2026, 12, 13),
    );
    expect(s.weekStart, DateTime(2026, 12, 7));
  });

  test('datesAreDateOnly', () {
    final s = OverviewSelection(
      today: DateTime(2026, 12, 9, 15, 30),
      chosen: DateTime(2026, 12, 8, 7),
    );
    expect(s.today, wed);
    expect(s.chosen, DateTime(2026, 12, 8));
  });
}
