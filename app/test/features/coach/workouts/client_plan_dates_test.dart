import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/coach/workouts/plans/client_plan_dates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fixtures.dart';

WorkoutPlanSummary _plan(String start, int weeks, {String status = 'ACTIVE'}) =>
    WorkoutPlanSummary.fromJson(
      workoutPlanSummaryJson(
        id: 'x$start',
        weeks: weeks,
        clientId: 'c1',
        startDate: start,
        status: status,
      ),
    );

void main() {
  test('nextMonday is today on a Monday', () {
    expect(nextMonday(DateTime(2026, 11, 16)), DateTime(2026, 11, 16));
    expect(nextMonday(DateTime(2026, 11, 18)), DateTime(2026, 11, 23));
    expect(nextMonday(DateTime(2026, 11, 22)), DateTime(2026, 11, 23));
  });

  test('planEndDate is the Sunday of the last week', () {
    expect(planEndDate(DateTime(2026, 11, 16), 8), DateTime(2027, 1, 10));
    expect(planEndDate(DateTime(2026, 11, 16), 1), DateTime(2026, 11, 22));
  });

  test('planPhase follows the dates, ended wins', () {
    final start = DateTime(2026, 11, 16);
    PlanPhase phase(DateTime today, {bool ended = false}) =>
        planPhase(start: start, weeks: 8, ended: ended, today: today);
    expect(phase(DateTime(2026, 11, 15)), PlanPhase.upcoming);
    expect(phase(DateTime(2026, 11, 16)), PlanPhase.current);
    expect(phase(DateTime(2027, 1, 10)), PlanPhase.current);
    expect(phase(DateTime(2027, 1, 11)), PlanPhase.finished);
    expect(phase(DateTime(2026, 11, 20), ended: true), PlanPhase.ended);
  });

  test('weekDates gives Monday to Sunday of a week', () {
    expect(weekDates(DateTime(2026, 11, 16), 2), (
      DateTime(2026, 11, 23),
      DateTime(2026, 11, 29),
    ));
  });

  test(
    'overlappingPlans: touching overlaps, adjacent does not, ended ignored',
    () {
      // Candidate: 2 weeks from 16 Nov to 29 Nov.
      final start = DateTime(2026, 11, 16);
      final touchingEnd = _plan('2026-11-09', 2); // 9 Nov - 22 Nov
      final touchingStart = _plan('2026-11-23', 1); // 23 Nov - 29 Nov
      final before = _plan('2026-11-09', 1); // 9 - 15 Nov
      final after = _plan('2026-11-30', 1); // 30 Nov - 6 Dec
      final ended = _plan('2026-11-16', 2, status: 'ENDED');
      final result = overlappingPlans(
        [touchingEnd, touchingStart, before, after, ended],
        start,
        2,
      );
      expect(result, [touchingEnd, touchingStart]);
    },
  );
}
