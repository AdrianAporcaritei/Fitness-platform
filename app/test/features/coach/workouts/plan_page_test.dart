import 'dart:convert';

import 'package:ana_fit_lab/core/widgets/star_rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _page = '/coach/workouts/plans/p1';
const _path = '/coach/workout-plans/p1';
const _wide = Size(1200, 900);
const _narrow = Size(500, 900);

final _upperA = planWorkoutSummaryJson(
  id: 'pw1',
  name: 'Upper A',
  dayIndex: 9,
  exerciseCount: 4,
);
final _lowerB = planWorkoutSummaryJson(id: 'pw2', name: 'Lower B');

Map<String, dynamic> _plan({
  int weeks = 2,
  List<Map<String, dynamic>>? workouts,
}) => workoutPlanJson(
  id: 'p1',
  name: 'Strength block',
  description: 'Eight weeks of lifting',
  weeks: weeks,
  workouts: workouts ?? [_lowerB, _upperA],
);

Future<FakeApi> _pump(
  WidgetTester t, {
  Size size = _wide,
  Map<String, dynamic>? plan,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: _page,
  size: size,
  setup: (api) {
    api.on('GET', _path, (_) => FakeResponse.json(200, plan ?? _plan()));
    // The plan route is nested in the list route, which loads beneath it.
    api.on(
      'GET',
      '/coach/workout-plans',
      (_) => FakeResponse.json(200, workoutPlanPageJson()),
    );
    api.on(
      'GET',
      '/coach/workouts',
      (_) => FakeResponse.json(
        200,
        workoutPageJson(
          items: [
            workoutItemJson(id: 'w1', name: 'Legs', exerciseCount: 6),
            workoutItemJson(id: 'w2', name: 'Push day'),
          ],
        ),
      ),
    );
    more?.call(api);
  },
);

Finder _day(int dayIndex) => find.byKey(Key('plan-day-$dayIndex'));

Finder _inDay(int dayIndex, String text) =>
    find.descendant(of: _day(dayIndex), matching: find.text(text));

Object? _json(Object? data) => jsonDecode(jsonEncode(data));

Future<void> _cardMenu(WidgetTester t, String id, String item) async {
  await t.tap(
    find.descendant(
      of: find.byKey(Key('plan-card-$id')),
      matching: find.byType(PopupMenuButton<void>),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.text(item));
  await t.pumpAndSettle();
}

Future<void> _weekMenu(WidgetTester t, int week) async {
  await t.tap(find.byKey(Key('plan-week-menu-$week')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('wide: a row per week, Mon-Sun columns, cards in their day', (
    t,
  ) async {
    await _pump(t);
    expect(find.text('Strength block'), findsOneWidget);
    expect(find.text('Eight weeks of lifting'), findsOneWidget);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Week 2'), findsOneWidget);
    for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(d), findsOneWidget);
    }
    expect(_inDay(9, 'Upper A'), findsOneWidget);
    expect(_inDay(9, '4 exercises'), findsOneWidget);
    expect(_inDay(0, 'Lower B'), findsOneWidget);
    expect(find.text('Plans'), findsOneWidget);
  });

  testWidgets('narrow: a section per week with a line per weekday', (t) async {
    await _pump(t, size: _narrow);
    expect(find.text('Week 1'), findsOneWidget);
    expect(find.text('Week 2'), findsOneWidget);
    // One line per weekday in each of the two weeks.
    expect(find.text('Wed'), findsNWidgets(2));
    expect(_inDay(9, 'Upper A'), findsOneWidget);
    expect(_inDay(9, 'Wed'), findsOneWidget);
  });

  testWidgets('+ adds the chosen library workout and shows the response', (
    t,
  ) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/workouts',
        (_) => FakeResponse.json(
          201,
          _plan(
            workouts: [
              _lowerB,
              planWorkoutSummaryJson(id: 'pw9', name: 'Legs', dayIndex: 1),
              _upperA,
            ],
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('plan-add-1')));
    await t.pumpAndSettle();
    expect(find.text('Add workout'), findsWidgets);
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    final post = api.requests.singleWhere(
      (r) => r.method == 'POST' && r.path.startsWith(_path),
    );
    expect(_json(post.data), {'libraryWorkoutId': 'w1', 'dayIndex': 1});
    expect(_inDay(1, 'Legs'), findsOneWidget);
    // The response is shown as is: no second GET.
    expect(api.count('GET', _path), 1);
  });

  testWidgets('Move to… sends the chosen week and weekday', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/workouts/pw2/move',
        (_) => FakeResponse.json(
          200,
          _plan(
            workouts: [
              _upperA,
              planWorkoutSummaryJson(id: 'pw2', name: 'Lower B', dayIndex: 11),
            ],
          ),
        ),
      ),
    );
    await _cardMenu(t, 'pw2', 'Move to…');
    final dialog = find.byKey(const Key('move-dialog'));
    expect(dialog, findsOneWidget);
    Finder moveButton() => find.descendant(
      of: dialog,
      matching: find.widgetWithText(FilledButton, 'Move'),
    );
    expect(t.widget<FilledButton>(moveButton()).onPressed, isNull);

    await t.tap(find.byType(DropdownButton<int>));
    await t.pumpAndSettle();
    await t.tap(find.text('Week 2').last);
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(ChoiceChip, 'Fri'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(moveButton());
    await t.pumpAndSettle();

    final post = api.requests.singleWhere(
      (r) => r.method == 'POST' && r.path.startsWith(_path),
    );
    expect(_json(post.data), {'dayIndex': 11});
    expect(_inDay(11, 'Lower B'), findsOneWidget);
  });

  testWidgets('Remove asks first, then deletes', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'DELETE',
        '$_path/workouts/pw1',
        (_) => FakeResponse.json(200, _plan(workouts: [_lowerB])),
      ),
    );
    await _cardMenu(t, 'pw1', 'Remove');
    expect(find.text('Remove workout?'), findsOneWidget);
    expect(
      find.text('Changes made to this copy will be lost.'),
      findsOneWidget,
    );
    await t.tap(find.widgetWithText(FilledButton, 'Remove'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_path/workouts/pw1'), 1);
    expect(find.text('Upper A'), findsNothing);
  });

  testWidgets('Remove cancelled sends nothing', (t) async {
    final api = await _pump(t);
    await _cardMenu(t, 'pw1', 'Remove');
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);
    expect(find.text('Upper A'), findsOneWidget);
  });

  testWidgets('Duplicate week calls the endpoint', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/weeks/1/duplicate',
        (_) => FakeResponse.json(201, _plan(weeks: 3)),
      ),
    );
    await _weekMenu(t, 1);
    await t.tap(find.text('Duplicate week'));
    await t.pumpAndSettle();
    expect(api.count('POST', '$_path/weeks/1/duplicate'), 1);
    expect(find.text('Week 3'), findsOneWidget);
  });

  testWidgets('Delete week with workouts asks first', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'DELETE',
        '$_path/weeks/2',
        (_) => FakeResponse.json(200, _plan(weeks: 1, workouts: [_lowerB])),
      ),
    );
    await _weekMenu(t, 2);
    await t.tap(find.text('Delete week'));
    await t.pumpAndSettle();
    expect(find.text('Delete week 2?'), findsOneWidget);
    expect(
      find.text('Its workouts will be deleted and later weeks move up.'),
      findsOneWidget,
    );
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_path/weeks/2'), 1);
    expect(find.text('Week 2'), findsNothing);
  });

  testWidgets('Delete week without workouts does not ask', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'DELETE',
        '$_path/weeks/1',
        (_) => FakeResponse.json(200, _plan(weeks: 1, workouts: [_upperA])),
      ),
      plan: _plan(workouts: [_upperA]),
    );
    await _weekMenu(t, 1);
    await t.tap(find.text('Delete week'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_path/weeks/1'), 1);
  });

  testWidgets('with one week there is no Delete week', (t) async {
    await _pump(t, plan: _plan(weeks: 1, workouts: [_lowerB]));
    await _weekMenu(t, 1);
    expect(find.text('Duplicate week'), findsOneWidget);
    expect(find.text('Delete week'), findsNothing);
  });

  testWidgets('a day with 5 workouts has + disabled', (t) async {
    await _pump(
      t,
      plan: _plan(
        workouts: [
          for (var i = 0; i < 5; i++)
            planWorkoutSummaryJson(id: 'f$i', name: 'Full $i'),
        ],
      ),
    );
    IconButton add(int day) =>
        t.widget<IconButton>(find.byKey(Key('plan-add-$day')));
    expect(add(0).onPressed, isNull);
    expect(add(1).onPressed, isNotNull);
  });

  testWidgets('at 52 weeks Add week and Duplicate week are disabled', (
    t,
  ) async {
    await _pump(t, plan: _plan(weeks: 52, workouts: []));
    await _weekMenu(t, 1);
    final duplicate = find.ancestor(
      of: find.text('Duplicate week'),
      matching: find.byType(PopupMenuItem<void>),
    );
    expect(t.widget<PopupMenuItem<void>>(duplicate).enabled, isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Duplicate week'), findsNothing);

    final addWeek = find.byKey(const Key('plan-add-week'));
    await t.scrollUntilVisible(
      addWeek,
      600,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('plan-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(t.widget<ButtonStyleButton>(addWeek).enabled, isFalse);
  });

  testWidgets('Add week calls the endpoint', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/weeks',
        (_) => FakeResponse.json(201, _plan(weeks: 3)),
      ),
    );
    await t.tap(find.byKey(const Key('plan-add-week')));
    await t.pumpAndSettle();
    expect(api.count('POST', '$_path/weeks'), 1);
    expect(find.text('Week 3'), findsOneWidget);
  });

  testWidgets('a 409 PLAN_DAY_FULL shows the message in a snackbar', (t) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/workouts',
        (_) => FakeResponse.problem(409, 'PLAN_DAY_FULL'),
      ),
    );
    final gets = api.count('GET', _path);
    await t.tap(find.byKey(const Key('plan-add-1')));
    await t.pumpAndSettle();
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    expect(find.text('This day already has 5 workouts.'), findsOneWidget);
    // The page may be stale, so the plan is fetched again.
    expect(api.count('GET', _path), gets + 1);
  });

  testWidgets('a 404 on an action goes back to the list', (t) async {
    await _pump(
      t,
      more: (api) => api.on(
        'POST',
        '$_path/weeks',
        (_) => FakeResponse.problem(404, 'WORKOUT_PLAN_NOT_FOUND'),
      ),
    );
    await t.tap(find.byKey(const Key('plan-add-week')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/plans');
    expect(find.text('This plan no longer exists.'), findsOneWidget);
  });

  testWidgets('tapping a card opens its editor', (t) async {
    await _pump(
      t,
      more: (api) => api.on(
        'GET',
        '$_path/workouts/pw1',
        (_) => FakeResponse.json(200, planWorkoutJson(id: 'pw1')),
      ),
    );
    await t.tap(find.text('Upper A'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/plans/p1/workouts/pw1');
  });

  testWidgets('the pencil edits name and description', (t) async {
    await _pump(
      t,
      more: (api) => api.on(
        'PUT',
        _path,
        (_) => FakeResponse.json(
          200,
          workoutPlanJson(
            id: 'p1',
            name: 'Power block',
            weeks: 2,
            workouts: [_lowerB, _upperA],
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('plan-edit-details')));
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextField, 'Plan name'),
      'Power block',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('Power block'), findsOneWidget);
    expect(_inDay(9, 'Upper A'), findsOneWidget);
  });

  group('client plan', () {
    Map<String, dynamic> clientPlan({
      String status = 'ACTIVE',
      String relationship = 'ACTIVE',
      List<Map<String, dynamic>>? workouts,
    }) => workoutPlanJson(
      id: 'p1',
      name: 'Strength 8w',
      weeks: 8,
      clientId: 'c1',
      clientFirstName: 'Ana',
      clientLastName: 'Pop',
      startDate: '2026-11-16',
      endDate: '2027-01-10',
      status: status,
      relationshipStatus: relationship,
      workouts:
          workouts ??
          [
            planWorkoutSummaryJson(
              id: 'pw1',
              name: 'Upper A',
              dayIndex: 9,
              scheduledDate: '2026-11-25',
            ),
            planWorkoutSummaryJson(
              id: 'pw2',
              name: 'Lower B',
              status: 'COMPLETED',
              scheduledDate: '2026-11-16',
            ),
          ],
    );

    Future<void> headerMenu(WidgetTester t, String item) async {
      await t.tap(find.byKey(const Key('plan-client-menu')));
      await t.pumpAndSettle();
      await t.tap(find.text(item));
      await t.pumpAndSettle();
    }

    testWidgets('a 404 on a client plan goes back to the Clients list', (
      t,
    ) async {
      await _pump(
        t,
        plan: clientPlan(),
        more: (api) => api.on(
          'POST',
          '$_path/end',
          (_) => FakeResponse.problem(404, 'WORKOUT_PLAN_NOT_FOUND'),
        ),
      );
      await headerMenu(t, 'End plan…');
      await t.tap(find.text('End plan'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/workouts/plans?kind=client');
    });

    testWidgets('shows client, dates, phase, dated week headers', (t) async {
      await _pump(t, plan: clientPlan());
      expect(find.text('Ana Pop'), findsOneWidget);
      expect(find.text('16 Nov – 10 Jan 2027'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Week 2 · 23–29 Nov'), findsOneWidget);
      expect(find.byKey(const Key('plan-assign')), findsNothing);
      expect(find.byKey(const Key('plan-banner')), findsNothing);
    });

    testWidgets('a completed card has an icon and no menu', (t) async {
      await _pump(t, plan: clientPlan());
      Finder menu(String id) => find.descendant(
        of: find.byKey(Key('plan-card-$id')),
        matching: find.byType(PopupMenuButton<void>),
      );
      expect(menu('pw2'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('plan-card-pw2')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(menu('pw1'), findsOneWidget);
    });

    testWidgets('planCardMissedAndStars', (t) async {
      await _pump(
        t,
        plan: clientPlan(
          workouts: [
            planWorkoutSummaryJson(
              id: 'pw1',
              name: 'Upper A',
              dayIndex: 9,
              scheduledDate: '2026-11-25',
              missed: true,
            ),
            planWorkoutSummaryJson(
              id: 'pw2',
              name: 'Lower B',
              status: 'COMPLETED',
              scheduledDate: '2026-11-16',
              rating: 5,
            ),
          ],
        ),
      );
      Finder inCard(String id, Finder what) =>
          find.descendant(of: find.byKey(Key('plan-card-$id')), matching: what);
      expect(inCard('pw1', find.text('Missed')), findsOneWidget);
      expect(inCard('pw1', find.byType(StarRating)), findsNothing);
      expect(inCard('pw2', find.text('Missed')), findsNothing);
      expect(
        t.widget<StarRating>(inCard('pw2', find.byType(StarRating))).value,
        5,
      );
    });

    testWidgets('narrow layout has dated headers too', (t) async {
      await _pump(t, size: _narrow, plan: clientPlan());
      expect(find.text('Week 2 · 23–29 Nov'), findsOneWidget);
    });

    testWidgets('an ended plan is read-only, menu has only Delete', (t) async {
      await _pump(t, plan: clientPlan(status: 'ENDED'));
      expect(find.byKey(const Key('plan-banner')), findsOneWidget);
      expect(
        find.text('This plan has ended and can no longer be changed.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('plan-add-0')), findsNothing);
      expect(find.byKey(const Key('plan-add-week')), findsNothing);
      expect(find.byKey(const Key('plan-week-menu-1')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('plan-card-pw1')),
          matching: find.byType(PopupMenuButton<void>),
        ),
        findsNothing,
      );
      await t.tap(find.byKey(const Key('plan-client-menu')));
      await t.pumpAndSettle();
      expect(find.text('Delete plan…'), findsOneWidget);
      expect(find.text('End plan…'), findsNothing);
      expect(find.text('Change start…'), findsNothing);
    });

    testWidgets('a paused client: banner, read-only, no menu (narrow)', (
      t,
    ) async {
      await _pump(
        t,
        size: _narrow,
        plan: clientPlan(relationship: 'PAUSED'),
      );
      expect(
        find.text(
          'The relationship with this client is paused; the plan is '
          'read-only.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('plan-client-menu')), findsNothing);
      expect(find.byKey(const Key('plan-add-0')), findsNothing);
      expect(find.byKey(const Key('plan-add-week')), findsNothing);
      expect(find.byKey(const Key('plan-week-menu-1')), findsNothing);
    });

    testWidgets('End plan confirms, calls /end and reloads', (t) async {
      final api = await _pump(
        t,
        plan: clientPlan(),
        more: (api) {
          api.on('POST', '$_path/end', (_) {
            api.on(
              'GET',
              _path,
              (_) => FakeResponse.json(200, clientPlan(status: 'ENDED')),
            );
            return FakeResponse.json(200, clientPlan(status: 'ENDED'));
          });
        },
      );
      await headerMenu(t, 'End plan…');
      expect(
        find.text('Planned workouts from today on will be removed.'),
        findsOneWidget,
      );
      await t.tap(find.text('End plan'));
      await t.pumpAndSettle();
      expect(
        api.requests.where((r) => r.method == 'POST' && r.path == '$_path/end'),
        hasLength(1),
      );
      expect(find.byKey(const Key('plan-banner')), findsOneWidget);
    });

    testWidgets('Change start picks a Monday and calls /start', (t) async {
      final api = await _pump(
        t,
        plan: clientPlan(),
        more: (api) => api.on(
          'POST',
          '$_path/start',
          (_) => FakeResponse.json(200, clientPlan()),
        ),
      );
      await headerMenu(t, 'Change start…');
      await t.tap(find.text('23'));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      final call = api.requests.singleWhere((r) => r.path == '$_path/start');
      expect((_json(call.data) as Map)['startDate'], startsWith('2026-11-23'));
    });

    testWidgets('Delete goes back to the clients list', (t) async {
      final api = await _pump(
        t,
        plan: clientPlan(),
        more: (api) =>
            api.on('DELETE', _path, (_) => FakeResponse.json(204, null)),
      );
      await headerMenu(t, 'Delete plan…');
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
      expect(currentLocation(t), '/coach/workouts/plans?kind=client');
    });

    testWidgets('PLAN_HAS_HISTORY on delete shows the message', (t) async {
      await _pump(
        t,
        plan: clientPlan(),
        more: (api) => api.on(
          'DELETE',
          _path,
          (_) => FakeResponse.json(409, {
            'code': 'PLAN_HAS_HISTORY',
            'message': 'x',
          }),
        ),
      );
      await headerMenu(t, 'Delete plan…');
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(
        find.text('This plan has completed workouts; end it instead.'),
        findsOneWidget,
      );
      expect(currentLocation(t), _page);
    });

    testWidgets('a card opens the booking editor with the plan', (t) async {
      await _pump(
        t,
        plan: clientPlan(),
        more: (api) => api.on(
          'GET',
          '/coach/scheduled-workouts/pw1',
          (_) => FakeResponse.json(404, {'code': 'WORKOUT_NOT_FOUND'}),
        ),
      );
      await t.tap(find.text('Upper A'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/workouts/calendar/pw1?plan=p1');
    });
  });
}
