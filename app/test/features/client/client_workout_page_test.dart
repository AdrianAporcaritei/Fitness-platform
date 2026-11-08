import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

/// `testNow` is 2026-10-11, so this date can be started.
const _today = '2026-10-11';

/// Serves `GET /me/workouts/w1` from [current], so a test can change what the
/// server answers after an action.
void _get(FakeApi api, Map<String, dynamic> Function() current) {
  api.on('GET', '/me/workouts/w1', (_) => FakeResponse.json(200, current()));
}

Map<String, dynamic> _inProgress({
  List<Map<String, dynamic>>? sets,
  Map<String, dynamic>? lastTime,
  bool canAct = true,
}) => clientWorkoutJson(
  status: 'IN_PROGRESS',
  scheduledDate: _today,
  startedAt: '2026-10-11T11:00:00Z',
  canAct: canAct,
  exercises: [
    clientWorkoutExerciseJson(
      lastTime: lastTime,
      sets:
          sets ??
          [
            clientWorkoutSetJson(id: 'set1', setNumber: 1),
            clientWorkoutSetJson(id: 'set2', setNumber: 2),
          ],
    ),
  ],
);

Map<String, dynamic> _doneSet(String id, int n) => clientWorkoutSetJson(
  id: id,
  setNumber: n,
  done: true,
  actualReps: 8,
  actualWeightKg: 60,
  completedAt: '2026-10-11T11:10:00Z',
);

Finder _field(String kind, String setId) =>
    find.byKey(ValueKey('set-$kind-$setId'));

bool _ticked(WidgetTester t, String setId) =>
    t.widget<Checkbox>(_field('done', setId)).value ?? false;

String _text(WidgetTester t, String kind, String setId) =>
    t.widget<TextField>(_field(kind, setId)).controller!.text;

Finder _inDialog(Finder f) =>
    find.descendant(of: find.byType(Dialog), matching: f);

void main() {
  testWidgets('previewHasStartAndSkip', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) => _get(api, () => clientWorkoutJson(scheduledDate: _today)),
    );
    expect(find.text('Push day'), findsWidgets);
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Start'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Skip'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('futurePreviewHasNoActions', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) =>
          _get(api, () => clientWorkoutJson(scheduledDate: '2026-11-04')),
    );
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('You can start this workout on its day.'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('loggingUsesStartResponse', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        // The preview still carries the set ids from before a coach edit.
        _get(
          api,
          () => clientWorkoutJson(
            scheduledDate: _today,
            exercises: [
              clientWorkoutExerciseJson(
                sets: [clientWorkoutSetJson(id: 'old1')],
              ),
            ],
          ),
        );
        api.on(
          'POST',
          '/me/workouts/w1/start',
          (_) => FakeResponse.json(
            200,
            _inProgress(sets: [clientWorkoutSetJson(id: 'new1')]),
          ),
        );
        api.on(
          'PUT',
          '/me/workouts/w1/sets/new1',
          (_) => FakeResponse.json(200, _doneSet('new1', 1)),
        );
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'Start'));
    await t.pumpAndSettle();
    expect(_field('done', 'old1'), findsNothing);
    await t.tap(_field('done', 'new1'));
    await t.pumpAndSettle();
    expect(api.count('PUT', '/me/workouts/w1/sets/new1'), 1);
    expect(api.count('GET', '/me/workouts/w1'), 1);
    expect(_ticked(t, 'new1'), isTrue);
  });

  testWidgets('tickSavesSet', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, _inProgress);
        api.on(
          'PUT',
          '/me/workouts/w1/sets/set1',
          (_) => FakeResponse.json(
            200,
            clientWorkoutSetJson(
              id: 'set1',
              done: true,
              actualReps: 7,
              actualWeightKg: 60,
              completedAt: '2026-10-11T11:10:00Z',
            ),
          ),
        );
      },
    );
    expect(find.text('0/2'), findsOneWidget);
    expect(_text(t, 'reps', 'set1'), '8');
    expect(_text(t, 'kg', 'set1'), '60');
    await t.enterText(_field('reps', 'set1'), '7');
    await t.tap(_field('done', 'set1'));
    await t.pumpAndSettle();
    final put = api.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.data, containsPair('done', true));
    expect(put.data, containsPair('actualReps', 7));
    expect(put.data, containsPair('actualWeightKg', 60));
    expect(_ticked(t, 'set1'), isTrue);
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('failedTickReverts', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, _inProgress);
        api.on(
          'PUT',
          '/me/workouts/w1/sets/set1',
          (_) => FakeResponse.problem(409, 'RELATIONSHIP_NOT_ACTIVE'),
        );
      },
    );
    await t.enterText(_field('reps', 'set1'), '7');
    await t.tap(_field('done', 'set1'));
    await t.pumpAndSettle();
    expect(_ticked(t, 'set1'), isFalse);
    expect(_text(t, 'reps', 'set1'), '8');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('editTickedSavesOnBlur', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(
          api,
          () => _inProgress(
            sets: [
              _doneSet('set1', 1),
              clientWorkoutSetJson(id: 'set2'),
            ],
          ),
        );
        api.on(
          'PUT',
          '/me/workouts/w1/sets/set1',
          (_) => FakeResponse.json(
            200,
            clientWorkoutSetJson(
              id: 'set1',
              done: true,
              actualReps: 8,
              actualWeightKg: 65,
              completedAt: '2026-10-11T11:10:00Z',
            ),
          ),
        );
      },
    );
    await t.enterText(_field('kg', 'set1'), '65');
    await t.pump();
    expect(api.count('PUT', '/me/workouts/w1/sets/set1'), 0);
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    expect(api.count('PUT', '/me/workouts/w1/sets/set1'), 1);
    final put = api.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.data, containsPair('done', true));
    expect(put.data, containsPair('actualReps', 8));
    expect(put.data, containsPair('actualWeightKg', 65));
    expect(_text(t, 'kg', 'set1'), '65');
  });

  testWidgets('lastTimeShown', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) => _get(
        api,
        () => _inProgress(
          lastTime: {
            'date': '2026-10-04',
            'sets': [
              {'reps': 8, 'weightKg': 60, 'rpe': null},
              {'reps': 8, 'weightKg': 60, 'rpe': null},
              {'reps': 7, 'weightKg': 60, 'rpe': null},
            ],
          },
        ),
      ),
    );
    expect(find.text('Last time: 60 kg × 8, 8, 7'), findsOneWidget);
    expect(find.text('Rest 90 s'), findsOneWidget);
  });

  testWidgets('progressCountsTicked', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) => _get(
        api,
        () => _inProgress(
          sets: [
            _doneSet('set1', 1),
            clientWorkoutSetJson(id: 'set2', setNumber: 2),
            clientWorkoutSetJson(id: 'set3', setNumber: 3),
          ],
        ),
      ),
    );
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('cancelOnlyWithoutTicks', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, _inProgress);
        api.on('PUT', '/me/workouts/w1/sets/set1', (r) {
          final done = (r.data as Map)['done'] == true;
          return FakeResponse.json(
            200,
            done ? _doneSet('set1', 1) : clientWorkoutSetJson(id: 'set1'),
          );
        });
        api.on(
          'POST',
          '/me/workouts/w1/cancel',
          (_) =>
              FakeResponse.json(200, clientWorkoutJson(scheduledDate: _today)),
        );
      },
    );
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    await t.tap(_field('done', 'set1'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.more_vert), findsNothing);
    await t.tap(_field('done', 'set1'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel workout'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w1/cancel'), 1);
    expect(find.widgetWithText(FilledButton, 'Start'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('finishWithEffortStarsComment', (t) async {
    var current = _inProgress(sets: [_doneSet('set1', 1)]);
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, () => current);
        api.on('POST', '/me/workouts/w1/finish', (_) {
          current = clientWorkoutJson(
            status: 'COMPLETED',
            scheduledDate: _today,
            perceivedExertion: 7,
            rating: 4,
            clientNotes: 'Felt good',
            exercises: [
              clientWorkoutExerciseJson(sets: [_doneSet('set1', 1)]),
            ],
          );
          return FakeResponse.json(200, current);
        });
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'Finish'));
    await t.pumpAndSettle();
    expect(find.text('How hard was it? (1–10)'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('effort-7')));
    await t.tap(find.byKey(const ValueKey('star-4')));
    await t.enterText(_inDialog(find.byType(TextField)), 'Felt good');
    await t.pump();
    await t.tap(_inDialog(find.widgetWithText(FilledButton, 'Finish')));
    await t.pumpAndSettle();
    final finish = api.requests.singleWhere(
      (r) => r.uri.path.endsWith('/finish'),
    );
    expect(finish.data, {
      'perceivedExertion': 7,
      'rating': 4,
      'comment': 'Felt good',
    });
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Effort 7/10'), findsOneWidget);
    expect(find.text('Felt good'), findsOneWidget);
    expect(find.text('Rate'), findsNothing);
  });

  testWidgets('finishWithoutStarsThenRate', (t) async {
    var current = _inProgress(sets: [_doneSet('set1', 1)]);
    Map<String, dynamic> completed({int? rating}) => clientWorkoutJson(
      status: 'COMPLETED',
      scheduledDate: _today,
      rating: rating,
      exercises: [
        clientWorkoutExerciseJson(sets: [_doneSet('set1', 1)]),
      ],
    );
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, () => current);
        api.on('POST', '/me/workouts/w1/finish', (_) {
          current = completed();
          return FakeResponse.json(200, current);
        });
        api.on('POST', '/me/workouts/w1/feedback', (_) {
          current = completed(rating: 5);
          return FakeResponse.json(200, current);
        });
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'Finish'));
    await t.pumpAndSettle();
    await t.tap(_inDialog(find.widgetWithText(FilledButton, 'Finish')));
    await t.pumpAndSettle();
    final finish = api.requests.singleWhere(
      (r) => r.uri.path.endsWith('/finish'),
    );
    expect(finish.data, {
      'perceivedExertion': null,
      'rating': null,
      'comment': null,
    });
    await t.tap(find.widgetWithText(OutlinedButton, 'Rate'));
    await t.pumpAndSettle();
    expect(find.text('Rate this workout'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('star-5')));
    await t.pump();
    await t.tap(_inDialog(find.widgetWithText(FilledButton, 'Rate')));
    await t.pumpAndSettle();
    final rate = api.requests.singleWhere(
      (r) => r.uri.path.endsWith('/feedback'),
    );
    expect(rate.data, {'rating': 5});
    expect(find.widgetWithText(OutlinedButton, 'Rate'), findsNothing);
  });

  testWidgets('finishWithNoSetsOffersSkip', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) {
        _get(api, _inProgress);
        api.on(
          'POST',
          '/me/workouts/w1/cancel',
          (_) =>
              FakeResponse.json(200, clientWorkoutJson(scheduledDate: _today)),
        );
        api.on(
          'POST',
          '/me/workouts/w1/skip',
          (_) => FakeResponse.json(
            200,
            clientWorkoutJson(status: 'SKIPPED', scheduledDate: _today),
          ),
        );
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'Finish'));
    await t.pumpAndSettle();
    expect(
      find.text("You haven't ticked any set. Skip the workout instead?"),
      findsOneWidget,
    );
    expect(find.text('How hard was it? (1–10)'), findsNothing);
    await t.tap(_inDialog(find.widgetWithText(FilledButton, 'Skip')));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w1/cancel'), 1);
    expect(find.text('Skip this workout?'), findsOneWidget);
    await t.tap(_inDialog(find.widgetWithText(FilledButton, 'Skip')));
    await t.pumpAndSettle();
    expect(api.count('POST', '/me/workouts/w1/skip'), 1);
  });

  testWidgets('completedShowsResults', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) => _get(
        api,
        () => clientWorkoutJson(
          status: 'COMPLETED',
          scheduledDate: _today,
          perceivedExertion: 8,
          rating: 4,
          clientNotes: 'Great session',
          exercises: [
            clientWorkoutExerciseJson(
              sets: [
                _doneSet('set1', 1),
                clientWorkoutSetJson(id: 'set2', setNumber: 2),
              ],
            ),
          ],
        ),
      ),
    );
    expect(find.text('Not done'), findsOneWidget);
    expect(find.text('Effort 8/10'), findsOneWidget);
    expect(find.text('Client note'), findsOneWidget);
    expect(find.text('Great session'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(4));
    expect(find.text('Rate'), findsNothing);
    expect(find.text('Finish'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('skippedShowsReason', (t) async {
    await pumpClientApp(
      t,
      location: '/workouts/w1',
      setup: (api) => _get(
        api,
        () => clientWorkoutJson(
          status: 'SKIPPED',
          scheduledDate: _today,
          clientNotes: 'Sick',
        ),
      ),
    );
    expect(find.text('Skip reason'), findsOneWidget);
    expect(find.text('Sick'), findsOneWidget);
    expect(find.text('Not done'), findsNWidgets(2));
    expect(find.text('Start'), findsNothing);
    expect(find.text('Rate'), findsNothing);
  });
}
