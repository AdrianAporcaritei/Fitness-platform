import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _list = '/coach/workouts/plans';
const _path = '/coach/workout-plans';

FakeResponse _rows(_) => FakeResponse.json(
  200,
  workoutPlanPageJson(
    items: [
      workoutPlanSummaryJson(
        id: 'p1',
        name: 'Strength block',
        weeks: 8,
        workoutCount: 24,
      ),
      workoutPlanSummaryJson(id: 'p2', name: 'Deload', weeks: 1),
    ],
  ),
);

Future<FakeApi> _pump(
  WidgetTester t, {
  String location = _list,
  FakeHandler? plans,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: location,
  setup: (api) {
    api.on(
      'GET',
      _path,
      plans ?? (_) => FakeResponse.json(200, workoutPlanPageJson()),
    );
    more?.call(api);
  },
);

Future<void> _openMenu(WidgetTester t, String name) async {
  final row = find.ancestor(
    of: find.text(name),
    matching: find.byType(InkWell),
  );
  await t.tap(
    find.descendant(
      of: row.first,
      matching: find.byType(PopupMenuButton<void>),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('shows rows with the weeks and workouts summary', (t) async {
    await _pump(t, plans: _rows);
    expect(find.text('Strength block'), findsOneWidget);
    expect(find.text('8 weeks · 24 workouts'), findsOneWidget);
    expect(find.text('1 week · 0 workouts'), findsOneWidget);
  });

  testWidgets('empty list shows the empty state', (t) async {
    await _pump(t);
    expect(
      find.text(
        "You haven't created a plan yet. Plans arrange your workouts over "
        'weeks and can later be assigned to clients.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('search sends q after the debounce', (t) async {
    final api = await _pump(t, plans: _rows);
    await t.enterText(find.byType(TextField), 'strength');
    await t.pump(const Duration(milliseconds: 100));
    expect(
      api.requests.where((r) => r.queryParameters.containsKey('q')),
      isEmpty,
    );
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(
      api.requests.lastWhere((r) => r.method == 'GET').queryParameters['q'],
      'strength',
    );
    expect(currentLocation(t), '$_list?q=strength');
  });

  testWidgets('New plan creates and opens the plan', (t) async {
    final api = await _pump(
      t,
      more: (api) => api
        ..on(
          'POST',
          _path,
          (_) =>
              FakeResponse.json(201, workoutPlanJson(id: 'p9', name: 'Mass')),
        )
        ..on(
          'GET',
          '$_path/p9',
          (_) =>
              FakeResponse.json(200, workoutPlanJson(id: 'p9', name: 'Mass')),
        ),
    );
    await t.tap(find.text('New plan').first);
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Plan name'), 'Mass');
    await t.enterText(
      find.widgetWithText(TextField, 'Description'),
      'Hypertrophy',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    final post = api.requests.singleWhere(
      (r) => r.method == 'POST' && r.path.endsWith(_path),
    );
    expect(jsonDecode(jsonEncode(post.data)), {
      'name': 'Mass',
      'description': 'Hypertrophy',
    });
    expect(currentLocation(t), '/coach/workouts/plans/p9');
  });

  testWidgets('blank name shows the field error from the server', (t) async {
    await _pump(
      t,
      more: (api) => api.on(
        'POST',
        _path,
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'name', 'code': 'REQUIRED'},
          ],
        ),
      ),
    );
    await t.tap(find.text('New plan').first);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(currentLocation(t), _list);
  });

  testWidgets('duplicate calls the endpoint and reloads', (t) async {
    final api = await _pump(
      t,
      plans: _rows,
      more: (api) => api.on(
        'POST',
        '$_path/p1/duplicate',
        (_) => FakeResponse.json(201, workoutPlanJson(id: 'p7')),
      ),
    );
    await _openMenu(t, 'Strength block');
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(api.count('POST', '$_path/p1/duplicate'), 1);
    expect(find.text('Plan duplicated'), findsOneWidget);
    expect(api.count('GET', _path), 2);
  });

  testWidgets('delete asks, calls the endpoint and reloads', (t) async {
    final api = await _pump(
      t,
      plans: _rows,
      more: (api) =>
          api.on('DELETE', '$_path/p1', (_) => FakeResponse.empty(204)),
    );
    await _openMenu(t, 'Strength block');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete plan?'), findsOneWidget);
    expect(
      find.textContaining('"Strength block" and all its workouts'),
      findsOneWidget,
    );
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_path/p1'), 1);
    expect(api.count('GET', _path), 2);
  });

  testWidgets('delete cancelled sends nothing', (t) async {
    final api = await _pump(t, plans: _rows);
    await _openMenu(t, 'Strength block');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_path/p1'), 0);
    expect(api.count('GET', _path), 1);
  });

  testWidgets('edit opens the details dialog and updates', (t) async {
    final api = await _pump(
      t,
      plans: _rows,
      more: (api) => api
        ..on(
          'GET',
          '$_path/p1',
          (_) => FakeResponse.json(200, workoutPlanJson(id: 'p1')),
        )
        ..on(
          'PUT',
          '$_path/p1',
          (_) => FakeResponse.json(200, workoutPlanJson(id: 'p1', name: 'New')),
        ),
    );
    await _openMenu(t, 'Strength block');
    await t.tap(find.text('Edit details'));
    await t.pumpAndSettle();
    expect(find.text('Plan details'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Plan name'), 'New');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(api.count('PUT', '$_path/p1'), 1);
    expect(api.count('GET', _path), 2);
  });

  group('client plans', () {
    // The app's "today" in tests is 2026-10-11.
    final clientRows = workoutPlanPageJson(
      items: [
        workoutPlanSummaryJson(
          id: 'c1',
          name: 'Strength 8w',
          weeks: 8,
          clientId: 'k1',
          clientFirstName: 'Maria',
          clientLastName: 'Popescu',
          startDate: '2026-11-16',
          endDate: '2027-01-10',
          status: 'ACTIVE',
          relationshipStatus: 'PAUSED',
        ),
        workoutPlanSummaryJson(
          id: 'c2',
          name: 'Old block',
          weeks: 2,
          clientId: 'k1',
          clientFirstName: 'Maria',
          clientLastName: 'Popescu',
          startDate: '2026-10-05',
          endDate: '2026-10-18',
          status: 'ACTIVE',
          relationshipStatus: 'ACTIVE',
        ),
        workoutPlanSummaryJson(
          id: 'c3',
          name: 'Stopped',
          weeks: 2,
          clientId: 'k1',
          clientFirstName: 'Maria',
          clientLastName: 'Popescu',
          startDate: '2026-10-05',
          endDate: '2026-10-18',
          status: 'ENDED',
          relationshipStatus: 'ACTIVE',
        ),
      ],
    );

    testWidgets('switching to Clients updates the URL and lists client rows', (
      t,
    ) async {
      final api = await _pump(
        t,
        plans: (r) => r.queryParameters['kind'] == 'CLIENT'
            ? FakeResponse.json(200, clientRows)
            : FakeResponse.json(200, workoutPlanPageJson()),
      );
      await t.tap(
        find.descendant(
          of: find.byKey(const Key('plans-kind')),
          matching: find.text('Clients'),
        ),
      );
      await t.pumpAndSettle();
      expect(currentLocation(t), '$_list?kind=client');
      expect(
        api.requests
            .lastWhere((r) => r.method == 'GET')
            .queryParameters['kind'],
        'CLIENT',
      );
      expect(find.text('Strength 8w'), findsOneWidget);
      expect(find.text('Maria Popescu'), findsNWidgets(3));
      expect(find.text('16 Nov – 10 Jan 2027'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Ended'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('New plan'), findsNothing);
    });

    testWidgets('a paused client\'s plan row has no Delete', (t) async {
      await _pump(
        t,
        location: '$_list?kind=client',
        plans: (_) => FakeResponse.json(200, clientRows),
      );
      await _openMenu(t, 'Strength 8w');
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('client row menu has Open and Delete, no Duplicate', (t) async {
      await _pump(
        t,
        location: '$_list?kind=client',
        plans: (_) => FakeResponse.json(200, clientRows),
      );
      await _openMenu(t, 'Old block');
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Duplicate'), findsNothing);
    });

    testWidgets('delete answering PLAN_HAS_HISTORY says to end the plan', (
      t,
    ) async {
      await _pump(
        t,
        location: '$_list?kind=client',
        plans: (_) => FakeResponse.json(200, clientRows),
        more: (api) => api.on(
          'DELETE',
          '$_path/c2',
          (_) => FakeResponse.json(409, {
            'code': 'PLAN_HAS_HISTORY',
            'message': 'x',
          }),
        ),
      );
      await _openMenu(t, 'Old block');
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(
        find.text('This plan has completed workouts; end it instead.'),
        findsOneWidget,
      );
    });
  });
}
