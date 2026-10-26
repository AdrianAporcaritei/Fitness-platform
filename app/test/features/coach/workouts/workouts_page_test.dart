import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _list = '/coach/workouts/library';

FakeResponse _rows(_) => FakeResponse.json(
  200,
  workoutPageJson(
    items: [
      workoutItemJson(
        id: 'w1',
        name: 'Push day',
        exerciseCount: 5,
        updatedAt: '2026-10-20T09:00:00Z',
      ),
      workoutItemJson(id: 'w2', name: 'Leg day', exerciseCount: 1),
    ],
  ),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/coach/workouts'))
    .queryParameters;

Future<FakeApi> _pump(
  WidgetTester t, {
  String location = _list,
  FakeHandler? workouts,
  void Function(FakeApi api)? more,
  Size? size,
}) => pumpCoach(
  t,
  location: location,
  size: size,
  setup: (api) {
    api.on(
      'GET',
      '/coach/workouts',
      workouts ?? (_) => FakeResponse.json(200, workoutPageJson()),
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
  testWidgets('shows rows with exercise count and updated date', (t) async {
    await _pump(t, workouts: _rows);
    expect(find.text('Push day'), findsOneWidget);
    expect(find.text('Leg day'), findsOneWidget);
    expect(find.text('5 exercises'), findsOneWidget);
    expect(find.text('1 exercise'), findsOneWidget);
    expect(find.textContaining('Updated Oct 20, 2026'), findsWidgets);
  });

  testWidgets('empty library shows the empty state and Create workout', (
    t,
  ) async {
    await _pump(t);
    expect(find.text("You haven't created a workout yet."), findsOneWidget);
    expect(find.text('Create workout'), findsWidgets);
  });

  testWidgets('search with no results shows no matches and Clear search', (
    t,
  ) async {
    final api = await _pump(t, location: '$_list?q=zzz');
    expect(find.text('No workouts match your search.'), findsOneWidget);
    await t.tap(find.text('Clear search'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
    expect(_lastQuery(api).containsKey('q'), isFalse);
  });

  testWidgets('error shows Retry and Retry reloads', (t) async {
    var fail = true;
    final api = await _pump(
      t,
      workouts: (r) =>
          fail ? FakeResponse.problem(500, 'INTERNAL_ERROR') : _rows(r),
    );
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Push day'), findsOneWidget);
    expect(api.count('GET', '/coach/workouts'), 2);
  });

  testWidgets('typing a search updates the URL after the debounce', (t) async {
    final api = await _pump(t, workouts: _rows);
    await t.enterText(find.byType(TextField), 'push');
    await t.pump(const Duration(milliseconds: 100));
    expect(_lastQuery(api).containsKey('q'), isFalse);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'push');
    expect(currentLocation(t), '$_list?q=push');
  });

  testWidgets('pagination goes to page 2', (t) async {
    final api = await _pump(
      t,
      workouts: (r) {
        final page = int.parse('${r.queryParameters['page'] ?? 0}');
        return FakeResponse.json(
          200,
          workoutPageJson(
            items: [workoutItemJson(id: 'p$page', name: 'Row $page')],
            page: page,
            totalItems: 25,
          ),
        );
      },
    );
    expect(find.text('Row 0'), findsOneWidget);
    await t.tap(find.byTooltip('Next page'));
    await t.pumpAndSettle();
    expect(find.text('Row 1'), findsOneWidget);
    expect(_lastQuery(api)['page'], 1);
    expect(currentLocation(t), '$_list?page=2');
  });

  testWidgets('duplicate calls the endpoint, shows Copy created and reloads', (
    t,
  ) async {
    final api = await _pump(
      t,
      workouts: _rows,
      more: (api) => api.on(
        'POST',
        '/coach/workouts/w1/duplicate',
        (_) => FakeResponse.json(201, workoutJson(id: 'w9')),
      ),
    );
    await _openMenu(t, 'Push day');
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/coach/workouts/w1/duplicate'), 1);
    expect(find.text('Copy created.'), findsOneWidget);
    expect(api.count('GET', '/coach/workouts'), 2);
  });

  testWidgets('delete asks, calls the endpoint, shows Workout deleted and '
      'reloads', (t) async {
    final api = await _pump(
      t,
      workouts: _rows,
      more: (api) => api.on(
        'DELETE',
        '/coach/workouts/w1',
        (_) => FakeResponse.empty(204),
      ),
    );
    await _openMenu(t, 'Push day');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete workout?'), findsOneWidget);
    expect(find.textContaining('"Push day" will be deleted'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/workouts/w1'), 1);
    expect(find.text('Workout deleted.'), findsOneWidget);
    expect(api.count('GET', '/coach/workouts'), 2);
  });

  testWidgets('delete cancelled sends nothing', (t) async {
    final api = await _pump(t, workouts: _rows);
    await _openMenu(t, 'Push day');
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/workouts/w1'), 0);
    expect(find.text('Workout deleted.'), findsNothing);
    expect(api.count('GET', '/coach/workouts'), 1);
  });

  testWidgets('Create workout opens /coach/workouts/library/new', (t) async {
    await _pump(t, workouts: _rows);
    await t.tap(find.text('Create workout'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/library/new');
  });

  testWidgets('row tap opens the editor', (t) async {
    await _pump(
      t,
      workouts: _rows,
      more: (api) => api.on(
        'GET',
        '/coach/workouts/w1',
        (_) => FakeResponse.json(200, workoutJson()),
      ),
    );
    await t.tap(find.text('Push day'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/library/w1');
  });

  testWidgets('fits a phone-width screen', (t) async {
    await _pump(t, workouts: _rows, size: const Size(390, 844));
    expect(find.text('Push day'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
