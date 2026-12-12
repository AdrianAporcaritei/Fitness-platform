import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../coach_test_support.dart';

const _long40 = 'Constantina-Alexandra Popescu-Ionescu ab';

/// A 40-character client with all four client reasons, and the same client
/// in Today.
Map<String, dynamic> _heavy() {
  expect(_long40.length, 40);
  return coachDashboardJson(
    active: 120,
    paused: 20,
    invited: 10,
    workoutsCompleted: 180,
    workoutsScheduled: 250,
    foodLogged: 70,
    foodWithTarget: 100,
    attention: [
      attentionItemJson(
        name: _long40,
        reasons: [
          attentionReasonJson(type: 'MISSED_WORKOUTS', count: 12),
          attentionReasonJson(type: 'NO_FOOD_LOGGED', count: 3),
          attentionReasonJson(type: 'OFF_TARGET', count: 1, ofDays: 5),
          attentionReasonJson(type: 'NOTHING_SCHEDULED', count: null),
        ],
      ),
    ],
    today: [
      todayWorkoutJson(
        clientName: _long40,
        workout: clientWorkoutSummaryJson(
          name: 'Legs',
          startTime: '18:00',
          status: 'IN_PROGRESS',
        ),
      ),
    ],
  );
}

Future<void> _pump(WidgetTester t, {Size? size}) => pumpCoach(
  t,
  location: '/coach/dashboard',
  size: size,
  setup: (api) => api.on(
    'GET',
    '/coach/dashboard',
    (_) => FakeResponse.json(200, _heavy()),
  ),
);

void main() {
  testWidgets('dashboardFitsAt390', (t) async {
    await _pump(t, size: const Size(390, 844));
    expect(t.takeException(), isNull);
    expect(find.text('Nothing scheduled this week'), findsOneWidget);

    await t.scrollUntilVisible(
      find.text('Legs'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Legs'), findsOneWidget);
    expect(t.takeException(), isNull);

    // One column: Needs attention above Today.
    final attention = t.getTopLeft(find.text('Needs attention'));
    final today = t.getTopLeft(find.text('Today'));
    expect(attention.dy, lessThan(today.dy));
  });

  testWidgets('desktopShowsListsSideBySide', (t) async {
    await _pump(t, size: const Size(1280, 900));
    expect(t.takeException(), isNull);
    final attention = t.getTopLeft(find.text('Needs attention'));
    final today = t.getTopLeft(find.text('Today'));
    expect(attention.dy, today.dy);
    expect(attention.dx, lessThan(today.dx));
  });
}
