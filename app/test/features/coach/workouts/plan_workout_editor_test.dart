import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _editor = '/coach/workouts/plans/p1/workouts/w1';
const _planPage = '/coach/workouts/plans/p1';
const _api = '/coach/workout-plans/p1/workouts/w1';
const _discard = 'Discard changes?';

Map<String, dynamic> _workout() => planWorkoutJson(
  id: 'w1',
  name: 'Upper Plan',
  planName: 'Upper Plan',
  dayIndex: 8,
  exercises: [
    workoutExerciseJson(sets: [workoutSetJson(), workoutSetJson(rpe: 8)]),
  ],
);

Future<FakeApi> _pump(WidgetTester t, {FakeHandler? get, FakeHandler? put}) =>
    pumpCoach(
      t,
      location: _editor,
      setup: (api) {
        api.on('GET', _api, get ?? (_) => FakeResponse.json(200, _workout()));
        api.on('PUT', _api, put ?? (_) => FakeResponse.json(200, _workout()));
        // The plan page shown after leaving, and the list beneath it.
        api.on(
          'GET',
          '/coach/workout-plans/p1',
          (_) => FakeResponse.json(
            200,
            // The second load (after a save) returns a renamed plan.
            workoutPlanJson(
              id: 'p1',
              name: api.count('GET', '/coach/workout-plans/p1') > 1
                  ? 'Renamed Plan'
                  : 'Upper Plan',
              weeks: 2,
            ),
          ),
        );
        api.on(
          'GET',
          '/coach/workout-plans',
          (_) => FakeResponse.json(200, workoutPlanPageJson()),
        );
      },
    );

Finder _cell(String path) => find.descendant(
  of: find.byKey(ValueKey(path)),
  matching: find.byType(TextField),
);

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save').first);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('loads the plan copy with its plan and day', (t) async {
    final api = await _pump(t);
    expect(api.count('GET', _api), 1);
    expect(find.text('Upper Plan · Week 2, Tue'), findsOneWidget);
    expect(find.text('Back Squat'), findsWidgets);
    expect(find.text('Duplicate'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    final tabs = t.widget<DefaultTabController>(
      find.byType(DefaultTabController).first,
    );
    expect(tabs.initialIndex, 1);
  });

  testWidgets('saving sends the body and returns to the plan page', (t) async {
    final api = await _pump(t);
    final workoutGets = api.count('GET', _api);
    await t.enterText(_cell('exercises[0].sets[0].reps'), '12');
    await t.pump();
    await _save(t);
    expect(api.count('GET', _api), greaterThan(workoutGets));
    final put = api.requests.lastWhere((r) => r.method == 'PUT');
    expect(put.path, endsWith(_api));
    final body = jsonDecode(jsonEncode(put.data)) as Map<String, dynamic>;
    expect(body['name'], 'Upper Plan');
    expect(
      ((body['exercises'] as List).single['sets'] as List).first['reps'],
      12,
    );
    expect(find.text('Workout saved.'), findsOneWidget);
    await t.tap(find.byTooltip('Back to plan'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _planPage);
    // The plan was reloaded: the plan page shows the fresh plan.
    expect(find.text('Renamed Plan'), findsWidgets);
  });

  testWidgets('a server field error shows on the set', (t) async {
    await _pump(
      t,
      put: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'exercises[0].sets[1].reps', 'code': 'OUT_OF_RANGE'},
        ],
      ),
    );
    await _save(t);
    expect(
      find.textContaining('This value is out of the allowed range.'),
      findsOneWidget,
    );
  });

  testWidgets('leaving with unsaved changes asks first', (t) async {
    await _pump(t);
    await t.enterText(_cell('exercises[0].sets[0].reps'), '12');
    await t.pump();
    await t.tap(find.byTooltip('Back to plan'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsOneWidget);
    expect(currentLocation(t), _editor);
  });

  testWidgets('a missing workout shows not-found with a way back', (t) async {
    await _pump(t, get: (_) => FakeResponse.problem(404, 'WORKOUT_NOT_FOUND'));
    expect(find.text('Workout not found.'), findsOneWidget);
    await t.tap(find.text('Back to plan'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _planPage);
  });
}
