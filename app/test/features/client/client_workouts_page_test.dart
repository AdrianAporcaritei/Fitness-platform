import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

void _lists(
  FakeApi api, {
  Map<String, dynamic>? upcoming,
  Map<String, dynamic>? history,
}) {
  api.on(
    'GET',
    '/me/workouts/upcoming',
    (_) => FakeResponse.json(
      200,
      upcoming ??
          clientWorkoutPageJson(
            items: [
              clientWorkoutSummaryJson(
                id: 'u1',
                name: 'Next up',
                scheduledDate: '2026-11-20',
                startTime: '18:00',
              ),
            ],
          ),
    ),
  );
  api.on(
    'GET',
    '/me/workouts/history',
    (_) => FakeResponse.json(
      200,
      history ??
          clientWorkoutPageJson(
            items: [
              clientWorkoutSummaryJson(
                id: 'h1',
                name: 'Done one',
                status: 'COMPLETED',
                perceivedExertion: 7,
                rating: 4,
              ),
              clientWorkoutSummaryJson(
                id: 'h2',
                name: 'Skipped one',
                status: 'SKIPPED',
              ),
              clientWorkoutSummaryJson(
                id: 'h3',
                name: 'Missed one',
                status: 'PLANNED',
                missed: true,
              ),
            ],
          ),
    ),
  );
}

void main() {
  testWidgets('upcomingTabDefault', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts',
      setup: (api) {
        _lists(api);
        api.on(
          'GET',
          '/me/workouts/u1',
          (_) => FakeResponse.json(200, clientWorkoutJson(id: 'u1')),
        );
      },
    );
    expect(find.text('Next up'), findsOneWidget);
    expect(find.text('Done one'), findsNothing);
    expect(api.count('GET', '/me/workouts/history'), 0);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    await t.tap(find.text('Next up'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/workouts/u1');
  });

  testWidgets('historyTabFromUrl', (t) async {
    await pumpClientApp(t, location: '/workouts?tab=history', setup: _lists);
    expect(find.text('Done one'), findsOneWidget);
    expect(find.text('Next up'), findsNothing);
  });

  testWidgets('tabsSwitchAndKeepUrl', (t) async {
    await pumpClientApp(t, location: '/workouts', setup: _lists);
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/workouts?tab=history');
    expect(find.text('Done one'), findsOneWidget);
    await t.tap(find.text('Upcoming'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/workouts');
    expect(find.text('Next up'), findsOneWidget);
  });

  testWidgets('historyShowsStatusEffortStars', (t) async {
    await pumpClientApp(t, location: '/workouts?tab=history', setup: _lists);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('7/10'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(4));
  });

  testWidgets('loadsNextPage', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts?tab=history',
      setup: (api) {
        api.on('GET', '/me/workouts/history', (r) {
          final page = r.uri.queryParameters['page'];
          return FakeResponse.json(
            200,
            page == '1'
                ? clientWorkoutPageJson(
                    page: 1,
                    totalPages: 2,
                    totalItems: 2,
                    items: [
                      clientWorkoutSummaryJson(id: 'h2', name: 'Second page'),
                    ],
                  )
                : clientWorkoutPageJson(
                    totalPages: 2,
                    totalItems: 2,
                    items: [
                      clientWorkoutSummaryJson(id: 'h1', name: 'First page'),
                    ],
                  ),
          );
        });
      },
    );
    expect(find.text('First page'), findsOneWidget);
    expect(find.text('Second page'), findsNothing);
    await t.ensureVisible(find.text('Next page'));
    await t.tap(find.text('Next page'));
    await t.pumpAndSettle();
    expect(find.text('First page'), findsOneWidget);
    expect(find.text('Second page'), findsOneWidget);
    expect(api.count('GET', '/me/workouts/history'), 2);
    expect(find.text('Next page'), findsNothing);
  });

  testWidgets('emptyHistory', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts?tab=history',
      setup: (api) =>
          _lists(api, history: clientWorkoutPageJson(items: [], totalPages: 0)),
    );
    expect(find.text('Done one'), findsNothing);
    expect(find.byIcon(Icons.history), findsWidgets);
  });
}
