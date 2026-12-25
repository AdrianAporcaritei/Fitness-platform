import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';
import '../../../support/avatar_finders.dart';

const _dashboard = '/coach/dashboard';

/// The dashboard of a coach with clients: two attention items and one
/// workout today.
Map<String, dynamic> _busy() => coachDashboardJson(
  active: 12,
  paused: 2,
  invited: 1,
  workoutsCompleted: 18,
  workoutsScheduled: 25,
  foodLogged: 7,
  foodWithTarget: 10,
  attention: [
    attentionItemJson(
      id: 'c1',
      name: 'Ana Pop',
      reasons: [
        attentionReasonJson(type: 'MISSED_WORKOUTS', count: 2),
        attentionReasonJson(type: 'NO_FOOD_LOGGED', count: 3),
      ],
    ),
    attentionItemJson(
      kind: 'INVITATION',
      id: 'i1',
      name: 'maria@x.ro',
      reasons: [attentionReasonJson(type: 'INVITATION_EXPIRED', count: null)],
    ),
  ],
  today: [
    todayWorkoutJson(
      clientId: 'c2',
      clientName: 'Dan Ilie',
      workout: clientWorkoutSummaryJson(
        id: 'w1',
        name: 'Legs',
        startTime: '09:00',
        status: 'COMPLETED',
      ),
    ),
  ],
);

Future<FakeApi> _pump(
  WidgetTester t,
  FakeHandler dashboard, {
  void Function(FakeApi api)? setup,
}) => pumpCoach(
  t,
  location: _dashboard,
  setup: (api) {
    api.on('GET', _dashboard, dashboard);
    setup?.call(api);
  },
);

FakeHandler _answer(Map<String, dynamic> json) =>
    (_) => FakeResponse.json(200, json);

void main() {
  testWidgets('showsTilesListsAndToday', (t) async {
    await _pump(t, _answer(_busy()));

    expect(find.text('12 active'), findsOneWidget);
    expect(find.text('2 paused · 1 invited'), findsOneWidget);
    expect(find.text('18 of 25'), findsOneWidget);
    expect(find.text('7 of 10'), findsOneWidget);
    expect(find.text('Need attention'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('Ana Pop'), findsOneWidget);
    expect(find.text('2 missed workouts'), findsOneWidget);
    expect(find.text('No food logged for 3+ days'), findsOneWidget);
    expect(find.text('maria@x.ro'), findsOneWidget);
    expect(find.text('Invitation expired'), findsOneWidget);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('Dan Ilie'), findsOneWidget);
    expect(find.text('Legs'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('untimed and planned: a dash and To do', (t) async {
    await _pump(
      t,
      _answer(
        coachDashboardJson(
          active: 1,
          today: [
            todayWorkoutJson(
              workout: clientWorkoutSummaryJson(name: 'Push day'),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('To do'), findsOneWidget);
    // The food tile (nobody has a target) and the untimed row.
    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('invitationWithoutLabelShowsFallbackName', (t) async {
    await _pump(
      t,
      _answer(
        coachDashboardJson(
          invited: 1,
          attention: [
            attentionItemJson(
              kind: 'INVITATION',
              id: 'i2',
              name: '',
              reasons: [
                attentionReasonJson(type: 'INVITATION_EXPIRED', count: null),
              ],
            ),
          ],
        ),
      ),
    );
    expect(find.text('Invitation'), findsOneWidget);
    expect(find.text('Invitation expired'), findsOneWidget);
  });

  testWidgets('foodTileDashWhenNobodyHasTarget', (t) async {
    await _pump(t, _answer(coachDashboardJson(active: 3)));
    expect(find.text('Food logged today'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining(' of '), findsOneWidget); // workouts only
  });

  testWidgets('allClearWhenNoAttention', (t) async {
    await _pump(t, _answer(coachDashboardJson(active: 3)));
    expect(find.text("Everyone's on track"), findsOneWidget);
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('emptyStateForNewCoach', (t) async {
    await _pump(t, _answer(coachDashboardJson()));
    expect(find.text('Add your first client'), findsOneWidget);
    expect(find.text('Workouts this week'), findsNothing);
    expect(find.text('Need attention'), findsNothing);
    expect(find.text('Needs attention'), findsNothing);

    await t.tap(find.text('Go to clients'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients');
  });

  testWidgets('errorShowsRetry', (t) async {
    var calls = 0;
    await _pump(t, (_) {
      calls++;
      return calls == 1
          ? FakeResponse.json(500, <String, Object>{})
          : FakeResponse.json(200, _busy());
    });
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('12 active'), findsNothing);

    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('12 active'), findsOneWidget);
  });

  testWidgets('refreshButtonReloads', (t) async {
    final api = await _pump(t, _answer(_busy()));
    expect(api.count('GET', _dashboard), 1);
    await t.tap(find.byTooltip('Refresh'));
    await t.pumpAndSettle();
    expect(api.count('GET', _dashboard), 2);
    expect(find.text('12 active'), findsOneWidget);
  });

  group('tapsNavigate', () {
    testWidgets('client row opens the client page', (t) async {
      await _pump(
        t,
        _answer(_busy()),
        // The client page shown after the tap; its cards may fail, the
        // location is what counts.
        setup: (api) {
          api.on(
            'GET',
            '/clients/c1',
            (_) => FakeResponse.json(200, clientSummaryJson()),
          );
          for (final tail in [
            'profile',
            'health-notes',
            'goals',
            'overview',
            'measurements',
            'nutrition-targets',
            'meal-plans',
            'weekly-reviews',
            'tasks',
          ]) {
            api.on(
              'GET',
              '/clients/c1/$tail',
              (_) => FakeResponse.json(500, {}),
            );
          }
        },
      );
      await t.tap(find.text('Ana Pop'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/clients/c1');
    });

    testWidgets('invitation row opens the invited clients', (t) async {
      await _pump(t, _answer(_busy()));
      await t.tap(find.text('maria@x.ro'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/clients?status=invited');
    });

    testWidgets('today row opens the booking with a dashboard back-link', (
      t,
    ) async {
      await _pump(
        t,
        _answer(_busy()),
        setup: (api) => api.on(
          'GET',
          '/coach/scheduled-workouts/w1',
          (_) => FakeResponse.json(200, scheduledWorkoutJson(id: 'w1')),
        ),
      );
      await t.tap(find.text('Legs'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/workouts/calendar/w1?from=dashboard');
    });
  });

  testWidgets('client rows show the avatar, invitations none', (t) async {
    await _pump(
      t,
      _answer(
        coachDashboardJson(
          active: 2,
          attention: [
            attentionItemJson(id: 'c1', name: 'Ana Pop', avatar: 'coach-bear'),
            attentionItemJson(id: 'c2', name: 'Ion Luca'),
            attentionItemJson(kind: 'INVITATION', id: 'i1', name: 'maria@x.ro'),
          ],
          today: [
            todayWorkoutJson(clientName: 'Dan Ilie', clientAvatar: 'stopwatch'),
            todayWorkoutJson(
              clientName: 'Eva Marin',
              workout: clientWorkoutSummaryJson(id: 'w2'),
            ),
          ],
        ),
      ),
    );
    expect(
      find.descendant(
        of: avatarOf('Ana Pop'),
        matching: avatarImage('coach-bear'),
      ),
      findsOneWidget,
    );
    expect(initialsOf('Ion Luca', 'IL'), findsOneWidget);
    expect(avatarOf('maria@x.ro'), findsNothing);
    // The names line up all the same.
    double left(String name) => t.getTopLeft(find.text(name)).dx;
    expect(left('Ion Luca'), left('Ana Pop'));
    expect(left('maria@x.ro'), left('Ana Pop'));
    expect(
      find.descendant(
        of: avatarOf('Dan Ilie'),
        matching: avatarImage('stopwatch'),
      ),
      findsOneWidget,
    );
    expect(initialsOf('Eva Marin', 'EM'), findsOneWidget);
  });
}
