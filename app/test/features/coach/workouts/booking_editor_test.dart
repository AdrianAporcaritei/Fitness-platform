import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ana_fit_lab/core/widgets/star_rating.dart';
import 'package:ana_fit_lab/features/workout_results/workout_results_view.dart';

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
  String? startTime,
  int? durationMinutes,
  String clientTimezone = 'Europe/Bucharest',
  String? planId,
  String? planName,
  int? dayIndex,
  int? rating,
  int? perceivedExertion,
  String? clientNotes,
  List<Map<String, dynamic>>? exercises,
}) => scheduledWorkoutJson(
  rating: rating,
  perceivedExertion: perceivedExertion,
  clientNotes: clientNotes,
  planId: planId,
  planName: planName,
  dayIndex: dayIndex,
  id: 'b1',
  name: 'Legs',
  clientFirstName: 'Maria',
  clientLastName: 'Popescu',
  scheduledDate: scheduledDate,
  status: status,
  relationshipStatus: relationshipStatus,
  startTime: startTime,
  durationMinutes: durationMinutes,
  clientTimezone: clientTimezone,
  exercises:
      exercises ??
      [
        workoutExerciseJson(sets: [workoutSetJson(), workoutSetJson(rpe: 8)]),
      ],
);

Future<FakeApi> _pump(
  WidgetTester t, {
  Map<String, dynamic>? booking,
  FakeHandler? put,
  FakeHandler? delete,
  String location = _booking,
  Map<String, dynamic>? plan,
}) => pumpCoach(
  t,
  location: location,
  setup: (api) {
    api.on('GET', _api, (_) => FakeResponse.json(200, booking ?? _json()));
    api.on(
      'PUT',
      _api,
      put ??
          (r) {
            final body = r.data as Map;
            return FakeResponse.json(
              200,
              _json(
                scheduledDate: body['scheduledDate'].toString().substring(
                  0,
                  10,
                ),
                startTime: body['startTime'] as String?,
                durationMinutes: body['durationMinutes'] as int?,
              ),
            );
          },
    );
    api.on('DELETE', _api, delete ?? (_) => FakeResponse.empty(204));
    _emptyCalendar(api);
    if (location.contains('clientPage=')) {
      // The client page shown after leaving for it; its cards may fail, the
      // location is what counts.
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
        api.on('GET', '/clients/c1/$tail', (_) => FakeResponse.json(500, {}));
      }
    }
    if (location.contains('plan=') || booking?['planId'] != null) {
      // The plan page shown after leaving for it.
      api.on(
        'GET',
        '/coach/workout-plans/p1',
        (_) => FakeResponse.json(200, plan ?? workoutPlanJson()),
      );
      api.on(
        'GET',
        '/coach/workout-plans',
        (_) => FakeResponse.json(200, workoutPlanPageJson()),
      );
    }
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

/// Opens the booking's time sheet from the header.
Future<void> _openTimeSheet(WidgetTester t) async {
  await t.tap(find.byTooltip('Time'));
  await t.pumpAndSettle();
}

/// Picks [hh]:[mm] in the time sheet's 24-hour picker (keyboard input).
Future<void> _pickTime(WidgetTester t, String hh, String mm) async {
  await t.tap(find.byKey(const Key('book-start-time')));
  await t.pumpAndSettle();
  await t.tap(find.byIcon(Icons.keyboard_outlined));
  await t.pumpAndSettle();
  final fields = find.byType(TextField);
  await t.enterText(fields.at(fields.evaluate().length - 2), hh);
  await t.enterText(fields.at(fields.evaluate().length - 1), mm);
  await t.tap(
    find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.text('OK'),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _closeTimeSheet(WidgetTester t) async {
  await t.tap(find.byKey(const Key('booking-time-done')));
  await t.pumpAndSettle();
}

int _gets(FakeApi api) => api.count('GET', _api);

/// A booking the client started or finished: the results, no form, no actions.
void expectResultsOnly() {
  expect(find.byType(WorkoutResultsView), findsOneWidget);
  expect(find.byType(TextField), findsNothing);
  expect(find.text('Save'), findsNothing);
  expect(find.text('Delete booking'), findsNothing);
  expect(find.byTooltip('Change date'), findsNothing);
  expect(find.byKey(const ValueKey('exercise-picker')), findsNothing);
  expect(find.text('Add set'), findsNothing);
}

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
    expect(tabs.initialIndex, 3);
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

  testWidgets('completedBookingShowsResults', (t) async {
    final api = await _pump(
      t,
      booking: _json(
        status: 'COMPLETED',
        rating: 4,
        perceivedExertion: 7,
        clientNotes: 'Felt strong',
        exercises: [
          workoutExerciseJson(
            sets: [
              workoutSetJson(
                actualReps: 9,
                actualWeightKg: 62.5,
                completedAt: '2026-11-04T10:00:00Z',
              ),
              workoutSetJson(),
            ],
          ),
        ],
      ),
    );
    expect(find.text("Completed workouts can't be changed."), findsOneWidget);
    expectResultsOnly();
    expect(find.text('Felt strong'), findsOneWidget);
    expect(find.text('Effort 7/10'), findsOneWidget);
    expect(find.text('9 × 62.5 kg'), findsOneWidget);
    expect(find.text('Not done'), findsOneWidget);
    expect(t.widget<StarRating>(find.byType(StarRating)).value, 4);
    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _calendar);
    expect(api.count('PUT', _api), 0);
  });

  testWidgets('skippedBookingShowsReason', (t) async {
    await _pump(
      t,
      booking: _json(status: 'SKIPPED', clientNotes: 'Was ill'),
    );
    expect(find.text('The client skipped this workout.'), findsOneWidget);
    expectResultsOnly();
    expect(find.text('Skip reason'), findsOneWidget);
    expect(find.text('Was ill'), findsOneWidget);
  });

  testWidgets('inProgressBookingShowsLoggedSets', (t) async {
    await _pump(
      t,
      booking: _json(
        status: 'IN_PROGRESS',
        exercises: [
          workoutExerciseJson(
            sets: [
              workoutSetJson(
                actualReps: 8,
                actualWeightKg: 65,
                completedAt: '2026-11-04T10:00:00Z',
              ),
            ],
          ),
        ],
      ),
    );
    expect(find.text('The client is doing this workout now.'), findsOneWidget);
    expectResultsOnly();
    expect(find.text('8 × 65 kg'), findsOneWidget);
  });

  testWidgets('a paused client\'s booking is read-only', (t) async {
    await _pump(t, booking: _json(relationshipStatus: 'PAUSED'));
    expect(
      find.text('This client is paused: the booking is read-only.'),
      findsOneWidget,
    );
    _expectReadOnly(t);
  });

  testWidgets('staleEditorShowsNotPlanned', (t) async {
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
          return FakeResponse.problem(409, 'WORKOUT_NOT_PLANNED');
        });
      },
    );
    expect(_gets(api), 1);
    await t.enterText(_cell('exercises[0].sets[0].reps'), '7');
    await t.pump();
    await _save(t);
    expect(
      find.text(
        "The client already started or finished this workout, so it can't be changed.",
      ),
      findsOneWidget,
    );
    expect(_gets(api), 2);
    expect(find.text("Completed workouts can't be changed."), findsOneWidget);
    expectResultsOnly();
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

  group('time', () {
    final timed = _json(startTime: '18:00', durationMinutes: 60);

    testWidgets('header shows the time range of a timed booking', (t) async {
      await _pump(t, booking: timed);
      expect(find.text('18:00–19:00'), findsOneWidget);
      expect(find.text('Any time'), findsNothing);
    });

    testWidgets('header shows Any time for an untimed booking', (t) async {
      await _pump(t);
      expect(find.text('Any time'), findsOneWidget);
    });

    testWidgets('a new time counts as unsaved; Save sends it', (t) async {
      final api = await _pump(t, booking: timed);
      await _openTimeSheet(t);
      expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, true);
      await _pickTime(t, '07', '30');
      await t.tap(find.text('60 min'));
      await t.pumpAndSettle();
      await t.tap(find.text('45 min').last);
      await t.pumpAndSettle();
      await _closeTimeSheet(t);
      expect(find.text('07:30–08:15'), findsOneWidget);

      await _back(t);
      expect(find.text(_discard), findsOneWidget);
      await t.tap(find.text('Keep editing'));
      await t.pumpAndSettle();

      await _save(t);
      final body = _lastPut(api);
      expect(body['startTime'], '07:30');
      expect(body['durationMinutes'], 45);
      expect(find.text('07:30–08:15'), findsOneWidget);

      await _back(t);
      expect(find.text(_discard), findsNothing);
      expect(currentLocation(t), _calendar);
    });

    testWidgets('dismissing the sheet keeps the time', (t) async {
      await _pump(t, booking: timed);
      await _openTimeSheet(t);
      await t.tap(find.byType(SwitchListTile));
      await t.pumpAndSettle();
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      expect(find.text('18:00–19:00'), findsOneWidget);
      await _back(t);
      expect(find.text(_discard), findsNothing);
    });

    testWidgets('an end after midnight disables Done in the sheet', (t) async {
      await _pump(t, booking: timed);
      await _openTimeSheet(t);
      await _pickTime(t, '23', '30');
      expect(find.text('Ends after midnight.'), findsOneWidget);
      expect(
        t
            .widget<FilledButton>(find.byKey(const Key('booking-time-done')))
            .onPressed,
        isNull,
      );
    });

    testWidgets('turning the time off: Save sends no time (putWithoutTime)', (
      t,
    ) async {
      final api = await _pump(t, booking: timed);
      await _openTimeSheet(t);
      await t.tap(find.byType(SwitchListTile));
      await t.pumpAndSettle();
      await _closeTimeSheet(t);
      expect(find.text('Any time'), findsOneWidget);

      await _save(t);
      final body = _lastPut(api);
      // The generated model serializes absent optionals as null.
      expect(body['startTime'], isNull);
      expect(body['durationMinutes'], isNull);
      expect(find.text('Any time'), findsOneWidget);
      await _back(t);
      expect(find.text(_discard), findsNothing);
    });

    testWidgets('a completed booking shows its time without a button', (
      t,
    ) async {
      await _pump(
        t,
        booking: _json(
          status: 'COMPLETED',
          startTime: '18:00',
          durationMinutes: 60,
        ),
      );
      expect(find.text('18:00–19:00'), findsOneWidget);
      expect(find.byTooltip('Time'), findsNothing);
      expectResultsOnly();
    });

    testWidgets('another client timezone is noted', (t) async {
      // The signed-in coach (userJson) is in Europe/Bucharest.
      await _pump(
        t,
        booking: _json(
          startTime: '18:00',
          durationMinutes: 60,
          clientTimezone: 'Europe/London',
        ),
      );
      expect(find.text('client time (Europe/London)'), findsOneWidget);
    });

    testWidgets('an untimed booking has no client time note', (t) async {
      // The signed-in coach (userJson) is in Europe/Bucharest.
      await _pump(t, booking: _json(clientTimezone: 'Europe/London'));
      expect(find.text('Any time'), findsOneWidget);
      expect(find.textContaining('client time'), findsNothing);
    });

    testWidgets('the coach\'s own timezone is not noted', (t) async {
      await _pump(t, booking: timed);
      expect(find.textContaining('client time'), findsNothing);
    });
  });

  group('plan workout', () {
    final planJson = _json(planId: 'p1', planName: 'Strength 8w', dayIndex: 9);

    testWidgets('header shows the plan and day and opens the plan page', (
      t,
    ) async {
      await _pump(t, booking: planJson);
      expect(find.text('Strength 8w · Week 2, Wed'), findsOneWidget);
      await t.tap(find.byKey(const Key('booking-plan-link')));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/coach/workouts/plans/p1');
    });

    testWidgets('a plain booking has no plan header', (t) async {
      await _pump(t);
      expect(find.byKey(const Key('booking-plan-link')), findsNothing);
      expect(find.textContaining('Week'), findsNothing);
    });

    testWidgets('opened from a plan, Back returns to the plan', (t) async {
      await _pump(
        t,
        booking: planJson,
        location: '/coach/workouts/calendar/b1?plan=p1',
      );
      await _back(t);
      expect(currentLocation(t), '/coach/workouts/plans/p1');
    });

    testWidgets('opened from a client page, Back returns to the client', (
      t,
    ) async {
      await _pump(t, location: '/coach/workouts/calendar/b1?clientPage=c1');
      await _back(t);
      expect(currentLocation(t), '/coach/clients/c1');
    });

    testWidgets('opened from the dashboard, Back returns to the dashboard', (
      t,
    ) async {
      await _pump(t, location: '/coach/workouts/calendar/b1?from=dashboard');
      await _back(t);
      expect(currentLocation(t), '/coach/dashboard');
    });

    testWidgets('opened from a plan, Save then Back returns to the plan', (
      t,
    ) async {
      await _pump(
        t,
        booking: planJson,
        location: '/coach/workouts/calendar/b1?plan=p1',
      );
      await _save(t);
      await _back(t);
      expect(currentLocation(t), '/coach/workouts/plans/p1');
    });

    testWidgets('the date picker starts at the plan start', (t) async {
      await _pump(t, booking: planJson);
      await t.tap(find.byTooltip('Change date'));
      await t.pumpAndSettle();
      // Plan start is 2026-10-26 (Wed Nov 4 minus 9 days): Oct 25 is out.
      final picker = t.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(picker.firstDate, DateTime(2026, 10, 26));
    });

    testWidgets('OUT_OF_RANGE shows as the date field error', (t) async {
      await _pump(
        t,
        booking: planJson,
        put: (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'scheduledDate', 'code': 'OUT_OF_RANGE'},
          ],
        ),
      );
      await _pickDay(t, '6');
      await _save(t);
      expect(find.text('Pick a day inside the plan'), findsOneWidget);
      await _pickDay(t, '5');
      expect(find.text('Pick a day inside the plan'), findsNothing);
    });

    testWidgets('PLAN_DAY_FULL shows as the date field error', (t) async {
      await _pump(
        t,
        booking: planJson,
        put: (_) => FakeResponse.problem(409, 'PLAN_DAY_FULL'),
      );
      await _pickDay(t, '6');
      await _save(t);
      expect(find.text('This day already has 5 workouts.'), findsOneWidget);
    });

    testWidgets('a workout of an ended plan is read-only', (t) async {
      final api = await _pump(
        t,
        booking: planJson,
        plan: workoutPlanJson(
          clientId: 'c1',
          startDate: '2026-10-26',
          endDate: '2026-11-01',
          status: 'ENDED',
        ),
      );
      expect(
        find.text('This plan has ended and can no longer be changed.'),
        findsOneWidget,
      );
      _expectReadOnly(t);
      expect(api.count('PUT', _api), 0);
    });

    testWidgets('a skipped plan workout shows its results', (t) async {
      await _pump(
        t,
        booking: _json(
          planId: 'p1',
          planName: 'Strength 8w',
          dayIndex: 9,
          status: 'SKIPPED',
        ),
      );
      expect(find.text('The client skipped this workout.'), findsOneWidget);
      expectResultsOnly();
    });

    testWidgets('a plan that cannot load keeps the editor editable', (t) async {
      await _pump(t, booking: planJson);
      expect(find.text('Save'), findsWidgets);
    });

    testWidgets('409 PLAN_ENDED on save shows the message, then read-only', (
      t,
    ) async {
      var ended = false;
      await pumpCoach(
        t,
        location: _booking,
        setup: (a) {
          a.on('GET', _api, (_) => FakeResponse.json(200, planJson));
          a.on(
            'GET',
            '/coach/workout-plans/p1',
            (_) => FakeResponse.json(
              200,
              workoutPlanJson(
                clientId: 'c1',
                startDate: '2026-10-26',
                endDate: '2026-11-01',
                status: ended ? 'ENDED' : 'ACTIVE',
              ),
            ),
          );
          _emptyCalendar(a);
          a.on('PUT', _api, (_) {
            ended = true;
            return FakeResponse.problem(409, 'PLAN_ENDED');
          });
        },
      );
      await t.enterText(_cell('exercises[0].sets[0].reps'), '7');
      await t.pump();
      await _save(t);
      expect(
        find.text('This plan has ended and can no longer be changed.'),
        findsWidgets,
      );
      expect(find.text('Save'), findsNothing);
      _expectReadOnly(t);
    });

    testWidgets('the date picker ends at the plan end date', (t) async {
      await _pump(
        t,
        booking: planJson,
        plan: workoutPlanJson(
          clientId: 'c1',
          startDate: '2026-10-26',
          endDate: '2026-11-08',
          weeks: 2,
          status: 'ACTIVE',
        ),
      );
      await t.tap(find.byTooltip('Change date'));
      await t.pumpAndSettle();
      final picker = t.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(picker.lastDate, DateTime(2026, 11, 8));
    });
  });
}
