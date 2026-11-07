import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _page = '/coach/workouts/plans/p1';
const _path = '/coach/workout-plans';
const _client = '11111111-1111-4111-8111-111111111111';

// The app's "today" in tests is Sunday 2026-10-11: the next Monday is 12 Oct.
Future<FakeApi> _pump(
  WidgetTester t, {
  List<Map<String, dynamic>> clientPlans = const [],
}) => pumpCoach(
  t,
  location: _page,
  size: const Size(1200, 900),
  clients: (_) => FakeResponse.json(
    200,
    clientPageJson(
      items: [clientItemJson(id: _client, name: 'Maria Popescu')],
    ),
  ),
  setup: (api) {
    api.on(
      'GET',
      '$_path/p1',
      (_) => FakeResponse.json(
        200,
        workoutPlanJson(id: 'p1', name: 'Strength block', weeks: 4),
      ),
    );
    api.on(
      'GET',
      _path,
      (r) => FakeResponse.json(
        200,
        workoutPlanPageJson(
          items: r.queryParameters['kind'] == 'CLIENT' ? clientPlans : [],
        ),
      ),
    );
    api.on(
      'POST',
      '$_path/p1/assign',
      (_) => FakeResponse.json(
        201,
        workoutPlanJson(
          id: 'p9',
          name: 'Strength block',
          weeks: 4,
          clientId: _client,
          startDate: '2026-10-12',
          endDate: '2026-11-08',
          status: 'ACTIVE',
        ),
      ),
    );
    api.on(
      'GET',
      '$_path/p9',
      (_) => FakeResponse.json(
        200,
        workoutPlanJson(id: 'p9', name: 'Strength block', clientId: _client),
      ),
    );
  },
);

Future<void> _open(WidgetTester t) async {
  await t.tap(find.byKey(const Key('plan-assign')));
  await t.pumpAndSettle();
}

Future<void> _chooseClient(WidgetTester t) async {
  await t.tap(find.byKey(const Key('assign-client')));
  await t.pumpAndSettle();
  await t.tap(find.widgetWithText(ListTile, 'Maria Popescu'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('starts on the next Monday and shows the end', (t) async {
    await _pump(t);
    await _open(t);
    expect(find.text('Assign "Strength block"'), findsOneWidget);
    expect(find.text('Mon, Oct 12, 2026'), findsOneWidget);
    expect(find.text('Ends Sun, Nov 8, 2026'), findsOneWidget);
  });

  testWidgets('changing the start moves the end line', (t) async {
    await _pump(t);
    await _open(t);
    await t.tap(find.byKey(const Key('assign-start')));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.tap(find.text('19'));
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.text('Mon, Oct 19, 2026'), findsOneWidget);
    expect(find.text('Ends Sun, Nov 15, 2026'), findsOneWidget);
  });

  testWidgets('warns about an overlapping ACTIVE plan', (t) async {
    final api = await _pump(
      t,
      clientPlans: [
        workoutPlanSummaryJson(
          id: 'o1',
          name: 'Cutting',
          weeks: 2,
          clientId: _client,
          startDate: '2026-10-05',
          status: 'ACTIVE',
        ),
        workoutPlanSummaryJson(
          id: 'o2',
          name: 'Earlier',
          weeks: 1,
          clientId: _client,
          startDate: '2026-10-05',
          status: 'ENDED',
        ),
      ],
    );
    await _open(t);
    expect(find.byKey(const Key('assign-overlap')), findsNothing);
    await _chooseClient(t);
    final q = api.requests
        .lastWhere(
          (r) => r.method == 'GET' && r.path.endsWith('/coach/workout-plans'),
        )
        .queryParameters;
    expect(q['kind'], 'CLIENT');
    expect(q['clientId'], _client);
    expect(
      find.text('This client already has a plan in these weeks: Cutting'),
      findsOneWidget,
    );
  });

  testWidgets('Assign posts the client and start and opens the new plan', (
    t,
  ) async {
    final api = await _pump(t);
    await _open(t);
    expect(
      t
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Assign to client').last,
          )
          .onPressed,
      isNull,
    );
    await _chooseClient(t);
    await t.tap(find.widgetWithText(FilledButton, 'Assign to client').last);
    await t.pumpAndSettle();
    final post = api.requests.lastWhere((r) => r.method == 'POST');
    final d = post.data;
    final body = (d is String ? jsonDecode(d) : d) as Map<String, dynamic>;
    expect(body['clientId'], _client);
    expect(body['startDate'], startsWith('2026-10-12'));
    expect(currentLocation(t), '/coach/workouts/plans/p9');
  });
}
