import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _booking = '/coach/workouts/calendar/b1?date=2026-11-04';
const _calendar = '/coach/workouts/calendar?date=2026-11-04';
const _api = '/coach/scheduled-workouts/b1';
const _discard = 'Discard changes?';

Map<String, dynamic> _json({
  String status = 'PLANNED',
  String relationshipStatus = 'ACTIVE',
  String scheduledDate = '2026-11-04',
}) => scheduledWorkoutJson(
  id: 'b1',
  name: 'Legs',
  clientFirstName: 'Maria',
  clientLastName: 'Popescu',
  scheduledDate: scheduledDate,
  status: status,
  relationshipStatus: relationshipStatus,
  exercises: [
    workoutExerciseJson(sets: [workoutSetJson(), workoutSetJson(rpe: 8)]),
  ],
);

Future<FakeApi> _pump(
  WidgetTester t, {
  Map<String, dynamic>? booking,
  FakeHandler? put,
  FakeHandler? delete,
}) => pumpCoach(
  t,
  location: _booking,
  setup: (api) {
    api.on('GET', _api, (_) => FakeResponse.json(200, booking ?? _json()));
    api.on(
      'PUT',
      _api,
      put ??
          (r) => FakeResponse.json(
            200,
            _json(
              scheduledDate: (r.data as Map)['scheduledDate']
                  .toString()
                  .substring(0, 10),
            ),
          ),
    );
    api.on('DELETE', _api, delete ?? (_) => FakeResponse.empty(204));
    _emptyCalendar(api);
  },
);

/// The calendar page shown after leaving the editor.
void _emptyCalendar(FakeApi api) =>
    api.on('GET', '/coach/calendar', (_) => FakeResponse.json(200, <Object>[]));

Finder _cell(String path) => find.descendant(
  of: find.byKey(ValueKey(path)),
  matching: find.byType(TextField),
);

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save').first);
  await t.pumpAndSettle();
}

Map<String, dynamic> _lastPut(FakeApi api) => jsonDecode(
  jsonEncode(api.requests.lastWhere((r) => r.method == 'PUT').data),
) as Map<String, dynamic>;

Future<void> _back(WidgetTester t) async {
  await t.tap(find.byTooltip('Back to calendar'));
  await t.pumpAndSettle();
}

Future<void> _pickDay(WidgetTester t, String day) async {
  await t.tap(find.byTooltip('Change date'));
  await t.pumpAndSettle();
  await t.tap(find.text(day));
  await t.pumpAndSettle();
  await t.tap(find.text('OK'));
  await t.pumpAndSettle();
}

int _gets(FakeApi api) => api.count('GET', _api);

void _expectReadOnly(WidgetTester t) {
  expect(find.text('Save'), findsNothing);
  expect(find.text('Delete booking'), findsNothing);
  expect(find.byTooltip('Change date'), findsNothing);
  expect(find.byKey(const ValueKey('exercise-picker')), findsNothing);
  expect(find.text('Add set'), findsNothing);
  expect(find.byTooltip('Show menu'), findsNothing);
  expect(find.byIcon(Icons.drag_indicator), findsNothing);
  final fields = t.widgetList<TextField>(find.byType(TextField));
  expect(fields, isNotEmpty);
  for (final f in fields) {
    expect(f.enabled, isFalse);
  }
}

void main() {
  testWidgets('header shows the client and the date, Calendar tab selected', (
    t,
  ) async {
    await _pump(t);
    expect(find.text('Maria Popescu'), findsOneWidget);
    expect(find.text('Wed, Nov 4, 2026'), findsOneWidget);
    expect(t.widget<TextField>(_cell('name')).controller!.text, 'Legs');
    final tabs = t.widget<DefaultTabController>(
      find.byType(DefaultTabController),
    );
    expect(tabs.initialIndex, 2);
    expect(find.text('Duplicate'), findsNothing);
    expect(find.text('Delete booking'), findsOneWidget);
    expect(find.text('Save'), findsWidgets);
  });

  testWidgets('a new date counts as unsaved; Save sends it, then Back leaves', (
    t,
  ) async {
    final api = await _pump(t);
    await _pickDay(t, '6');
    expect(find.text('Fri, Nov 6, 2026'), findsOneWidget);

    await _back(t);
    expect(find.text(_discard), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();

    await _save(t);
    expect(api.count('PUT', _api), 1);
    final body = _lastPut(api);
    expect(body['scheduledDate'], startsWith('2026-11-06'));
    expect(body['name'], 'Legs');
    final exercises = body['exercises'] as List;
    expect(exercises.single['exerciseId'], 'e1');
    expect((exercises.single['sets'] as List).length, 2);
    expect(find.text('Workout saved.'), findsOneWidget);

    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _calendar);
  });

  testWidgets('edited reps are saved; a field error shows under the field', (
    t,
  ) async {
    var fail = false;
    final api = await _pump(
      t,
      put: (r) => fail
          ? FakeResponse.problem(
              400,
              'VALIDATION_FAILED',
              errors: [
                {'field': 'exercises[0].sets[0].reps', 'code': 'OUT_OF_RANGE'},
              ],
            )
          : FakeResponse.json(200, _json()),
    );
    await t.enterText(_cell('exercises[0].sets[0].reps'), '7');
    await t.pump();
    await _save(t);
    final sets = (_lastPut(api)['exercises'] as List)[0]['sets'] as List;
    expect(sets[0]['reps'], 7);

    fail = true;
    await t.enterText(_cell('exercises[0].sets[0].reps'), '20');
    await t.pump();
    await _save(t);
    expect(api.count('PUT', _api), 2);
    expect(
      find.text('Reps: This value is out of the allowed range.'),
      findsOneWidget,
    );
  });

  testWidgets('a completed booking is read-only', (t) async {
    final api = await _pump(t, booking: _json(status: 'COMPLETED'));
    expect(find.text("Completed workouts can't be changed."), findsOneWidget);
    _expectReadOnly(t);
    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _calendar);
    expect(api.count('PUT', _api), 0);
  });

  testWidgets('a paused client\'s booking is read-only', (t) async {
    await _pump(t, booking: _json(relationshipStatus: 'PAUSED'));
    expect(
      find.text('This client is paused: the booking is read-only.'),
      findsOneWidget,
    );
    _expectReadOnly(t);
  });

  testWidgets('409 WORKOUT_COMPLETED on save reloads the booking', (t) async {
    var completed = false;
    late FakeApi api;
    api = await pumpCoach(
      t,
      location: _booking,
      setup: (a) {
        a.on(
          'GET',
          _api,
          (_) => FakeResponse.json(
            200,
            _json(status: completed ? 'COMPLETED' : 'PLANNED'),
          ),
        );
        _emptyCalendar(a);
        a.on('PUT', _api, (_) {
          completed = true;
          return FakeResponse.problem(409, 'WORKOUT_COMPLETED');
        });
      },
    );
    expect(_gets(api), 1);
    await t.enterText(_cell('exercises[0].sets[0].reps'), '7');
    await t.pump();
    await _save(t);
    expect(
      find.text("This workout is completed and can't be changed."),
      findsOneWidget,
    );
    expect(_gets(api), 2);
    expect(find.text("Completed workouts can't be changed."), findsOneWidget);
    _expectReadOnly(t);
    await _back(t);
    expect(find.text(_discard), findsNothing);
  });

  testWidgets('404 on save says the booking is gone and goes back', (t) async {
    await _pump(t, put: (_) => FakeResponse.problem(404, 'WORKOUT_NOT_FOUND'));
    await t.enterText(_cell('exercises[0].sets[0].reps'), '7');
    await t.pump();
    await _save(t);
    expect(find.text('This booking can no longer be edited.'), findsOneWidget);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _calendar);
  });

  testWidgets('Delete booking asks, deletes and goes back to the calendar', (
    t,
  ) async {
    final api = await _pump(t);
    await t.tap(find.text('Delete booking'));
    await t.pumpAndSettle();
    expect(
      find.text(
        "Remove Legs from Maria Popescu's calendar on Wed, Nov 4, 2026?",
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Delete booking').last);
    await t.pumpAndSettle();
    expect(api.count('DELETE', _api), 1);
    expect(currentLocation(t), _calendar);
    expect(find.text('Booking deleted.'), findsOneWidget);
  });

  testWidgets('a booking that cannot be loaded offers Back to calendar', (
    t,
  ) async {
    await pumpCoach(
      t,
      location: _booking,
      setup: (a) {
        _emptyCalendar(a);
        a.on(
          'GET',
          _api,
          (_) => FakeResponse.problem(404, 'WORKOUT_NOT_FOUND'),
        );
      },
    );
    expect(find.text('This booking can no longer be edited.'), findsOneWidget);
    await t.tap(find.text('Back to calendar'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _calendar);
  });

  testWidgets('Calendar tab returns to the calendar view it came from', (
    t,
  ) async {
    await pumpCoach(
      t,
      location: '/coach/workouts/calendar/b1?view=month&date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      setup: (api) {
        api.on('GET', _api, (_) => FakeResponse.json(200, _json()));
        api.on(
          'GET',
          '/clients/11111111-1111-4111-8111-111111111111',
          (_) => FakeResponse.json(200, clientSummaryJson()),
        );
        _emptyCalendar(api);
      },
    );
    await t.tap(find.widgetWithText(Tab, 'Calendar'));
    await t.pumpAndSettle();
    final uri = Uri.parse(currentLocation(t));
    expect(uri.path, '/coach/workouts/calendar');
    expect(uri.queryParameters['view'], 'month');
    expect(uri.queryParameters['date'], '2026-11-04');
    expect(
      uri.queryParameters['client'],
      '11111111-1111-4111-8111-111111111111',
    );
  });

  testWidgets('a booking dated before the picker range opens the picker', (
    t,
  ) async {
    await _pump(t, booking: _json(scheduledDate: '1999-12-31'));
    await t.tap(find.byTooltip('Change date'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });
}
