import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _overviewPath = '/clients/11111111-1111-1111-1111-111111111111/overview';

void _today(FakeApi api, Map<String, dynamic> body) {
  api.on('GET', _overviewPath, (_) => FakeResponse.json(200, body));
}

/// The workout page the home page navigates to loads its workout.
void _detail(FakeApi api, String id) {
  api.on(
    'GET',
    '/me/workouts/$id',
    (_) => FakeResponse.json(
      200,
      clientWorkoutJson(id: id, status: 'IN_PROGRESS'),
    ),
  );
}

void main() {
  testWidgets('showsInProgressFirst', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _detail(api, 'w9');
        _today(
          api,
          clientOverviewJson(
            inProgress: clientWorkoutSummaryJson(
              id: 'w9',
              name: 'Leg day',
              status: 'IN_PROGRESS',
              setCount: 12,
              doneSetCount: 3,
            ),
            workouts: [clientWorkoutSummaryJson(id: 'w1', name: 'Push day')],
          ),
        );
      },
    );
    expect(find.text('In progress'), findsWidgets);
    expect(find.text('3/12 sets'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Leg day')).dy,
      lessThan(t.getTopLeft(find.text('Push day')).dy),
    );
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/workouts/w9');
  });

  testWidgets('startOpensWorkout', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(api, clientOverviewJson());
        _detail(api, 'w1');
        api.on(
          'POST',
          '/me/workouts/w1/start',
          (_) =>
              FakeResponse.json(200, clientWorkoutJson(status: 'IN_PROGRESS')),
        );
      },
    );
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('1 exercise'), findsOneWidget);
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w1/start'), 1);
    expect(currentLocation(t), '/workouts/w1');
  });

  testWidgets('startFailureShowsMessage', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(api, clientOverviewJson());
        api.on(
          'POST',
          '/me/workouts/w1/start',
          (_) => FakeResponse.problem(409, 'ANOTHER_WORKOUT_IN_PROGRESS'),
        );
      },
    );
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/home');
    expect(
      find.text(
        'You already have a workout in progress. Finish or cancel it first.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('doneAndSkippedTodayOnlyView', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(
        api,
        clientOverviewJson(
          workouts: [
            clientWorkoutSummaryJson(id: 'w1', status: 'COMPLETED'),
            clientWorkoutSummaryJson(id: 'w2', name: 'Pull', status: 'SKIPPED'),
          ],
        ),
      ),
    );
    expect(find.text('View'), findsNWidgets(2));
    expect(find.text('Start'), findsNothing);
  });

  testWidgets('missedHasDoItNowAndSkip', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(
          api,
          clientOverviewJson(
            workouts: [],
            missed: [
              clientWorkoutSummaryJson(
                id: 'w3',
                name: 'Old one',
                scheduledDate: '2026-11-02',
                missed: true,
              ),
            ],
          ),
        );
        _detail(api, 'w3');
        api.on(
          'POST',
          '/me/workouts/w3/start',
          (_) => FakeResponse.json(
            200,
            clientWorkoutJson(id: 'w3', status: 'IN_PROGRESS'),
          ),
        );
      },
    );
    expect(find.text('Missed'), findsWidgets);
    expect(find.text('Do it now'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await t.tap(find.text('Do it now'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w3/start'), 1);
    expect(currentLocation(t), '/workouts/w3');
  });

  testWidgets('skipDialogSendsReason', (t) async {
    Object? body;
    var todayCalls = 0;
    final api = await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        api.on('GET', _overviewPath, (_) {
          todayCalls++;
          return FakeResponse.json(
            200,
            todayCalls == 1
                ? clientOverviewJson(
                    workouts: [],
                    missed: [clientWorkoutSummaryJson(id: 'w3', missed: true)],
                  )
                : clientOverviewJson(workouts: []),
          );
        });
        api.on('POST', '/me/workouts/w3/skip', (r) {
          body = r.data is String ? jsonDecode(r.data as String) : r.data;
          return FakeResponse.json(
            200,
            clientWorkoutJson(id: 'w3', status: 'SKIPPED'),
          );
        });
      },
    );
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text('Skip this workout?'), findsOneWidget);
    expect(find.text('Reason (optional)'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Sick');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Skip'),
      ),
    );
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w3/skip'), 1);
    expect((body as Map)['reason'], 'Sick');
    expect(find.text('Skip this workout?'), findsNothing);
    expect(todayCalls, 2);
    expect(find.text('Do it now'), findsNothing);
  });

  testWidgets('skipDialogCancelDoesNothing', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(
        api,
        clientOverviewJson(
          workouts: [],
          missed: [clientWorkoutSummaryJson(id: 'w3', missed: true)],
        ),
      ),
    );
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w3/skip'), 0);
  });

  testWidgets('notActiveHidesActionsAndShowsBanner', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(
        api,
        clientOverviewJson(
          canAct: false,
          workouts: [clientWorkoutSummaryJson(id: 'w1')],
          missed: [
            clientWorkoutSummaryJson(id: 'w3', name: 'Old', missed: true),
          ],
        ),
      ),
    );
    expect(
      find.text(
        'Your coaching is paused or ended, so your workouts are view-only.',
      ),
      findsOneWidget,
    );
    expect(find.text('Start'), findsNothing);
    expect(find.text('Do it now'), findsNothing);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('View'), findsNothing);
  });

  testWidgets('emptyToday', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(api, clientOverviewJson(workouts: [])),
    );
    expect(find.text('Rest day'), findsOneWidget);
  });

  testWidgets('loadErrorHasRetry', (t) async {
    var n = 0;
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => api.on('GET', _overviewPath, (_) {
        n++;
        return n == 1
            ? FakeResponse.problem(500, 'INTERNAL_ERROR')
            : FakeResponse.json(200, clientOverviewJson(workouts: []));
      }),
    );
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Rest day'), findsOneWidget);
  });

  testWidgets('romanian', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      locale: 'ro',
      setup: (api) => _today(api, clientOverviewJson(workouts: [])),
    );
    expect(find.text('Zi de odihnă'), findsOneWidget);
  });

  testWidgets('startsTodaysWorkoutFromOverview', (t) async {
    var calls = 0;
    final api = await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        api.on('GET', _overviewPath, (_) {
          calls++;
          return FakeResponse.json(200, clientOverviewJson());
        });
        _detail(api, 'w1');
        api.on(
          'POST',
          '/me/workouts/w1/start',
          (_) =>
              FakeResponse.json(200, clientWorkoutJson(status: 'IN_PROGRESS')),
        );
      },
    );
    expect(find.text('Oat bowl'), findsOneWidget);
    expect(find.text('Back squat · 4 × 6 · 90 kg'), findsOneWidget);
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w1/start'), 1);
    expect(currentLocation(t), '/workouts/w1');
    expect(calls, greaterThan(1), reason: 'the overview was invalidated');
  });

  testWidgets('inProgressBannerOnTop', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(
        api,
        clientOverviewJson(
          inProgress: clientWorkoutSummaryJson(
            id: 'w9',
            name: 'Leg day',
            status: 'IN_PROGRESS',
            setCount: 12,
            doneSetCount: 3,
          ),
        ),
      ),
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Leg day')).dy,
      lessThan(t.getTopLeft(find.textContaining('Week of')).dy),
    );
    expect(
      t.getTopLeft(find.text('Leg day')).dy,
      lessThan(t.getTopLeft(find.text('Complete your profile')).dy),
    );
  });

  testWidgets('noActionsWhenCannotAct', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => _today(
        api,
        clientOverviewJson(
          canAct: false,
          missed: [clientWorkoutSummaryJson(id: 'w3', missed: true)],
        ),
      ),
    );
    expect(find.byType(FilledButton), findsOneWidget); // Complete profile
    expect(find.text('Start'), findsNothing);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('pastDayCardsHaveNoActions', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) => api.on('GET', _overviewPath, (r) {
        final past = r.queryParameters['date'] != null;
        return FakeResponse.json(
          200,
          past
              ? clientOverviewJson(
                  date: '2026-12-02',
                  workouts: [clientWorkoutSummaryJson(name: 'Last week')],
                )
              : clientOverviewJson(),
        );
      }),
    );
    expect(find.text('Start'), findsOneWidget);
    await t.tap(find.byTooltip('Previous week'));
    await t.pumpAndSettle();
    expect(find.text('Last week'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Skip'), findsNothing);
  });

  const own = '/clients/11111111-1111-1111-1111-111111111111/profile';

  testWidgets('shows Complete your profile until it exists', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(api, clientOverviewJson(workouts: []));
        const c = '/clients/11111111-1111-1111-1111-111111111111';
        api.on('GET', c, (_) => FakeResponse.json(200, clientSummaryJson()));
        api.on(
          'GET',
          '$c/health-notes',
          (_) => FakeResponse.json(200, <Object>[]),
        );
        api.on('GET', '$c/goals', (_) => FakeResponse.json(200, <Object>[]));
        api.on(
          'GET',
          '$c/measurements',
          (_) => FakeResponse.json(200, measurementListJson([])),
        );
      },
    );
    expect(find.text('Complete your profile'), findsOneWidget);
    expect(find.text('My profile'), findsNothing);
    await t.tap(find.widgetWithText(FilledButton, 'Complete profile'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/profile');
  });

  testWidgets('shows My profile link once completed', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(api, clientOverviewJson(workouts: []));
        api.on('GET', own, (_) => FakeResponse.json(200, clientProfileJson()));
      },
    );
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Complete your profile'), findsNothing);
  });

  testWidgets('shows My profile when the profile fails to load', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      setup: (api) {
        _today(api, clientOverviewJson(workouts: []));
        api.on('GET', own, (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'));
      },
    );
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Complete your profile'), findsNothing);
  });
}
