import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _list = '/coach/workouts/library';
const _editor = '/coach/workouts/library/w1';
const _outOfRange = 'This value is out of the allowed range.';

Map<String, dynamic> _workout({List<Map<String, dynamic>>? exercises}) =>
    workoutJson(
      description: 'Upper body',
      exercises:
          exercises ??
          [
            workoutExerciseJson(
              sets: [workoutSetJson(), workoutSetJson(rpe: 8)],
            ),
            workoutExerciseJson(
              exerciseId: 'e2',
              name: 'Bench Press',
              primary: 'CHEST',
              restSeconds: null,
              sets: [workoutSetJson(setType: 'WARMUP', reps: 12, weightKg: 40)],
            ),
          ],
    );

Future<FakeApi> _pump(
  WidgetTester t, {
  Map<String, dynamic>? workout,
  FakeHandler? get,
  FakeHandler? put,
  Size? size,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: _editor,
  size: size,
  setup: (api) {
    api.on(
      'GET',
      '/coach/workouts/w1',
      get ?? (_) => FakeResponse.json(200, workout ?? _workout()),
    );
    api.on(
      'PUT',
      '/coach/workouts/w1',
      put ?? (r) => FakeResponse.json(200, workout ?? _workout()),
    );
    more?.call(api);
  },
);

Finder _cell(String path) => find.descendant(
  of: find.byKey(ValueKey(path)),
  matching: find.byType(TextField),
);

String _text(WidgetTester t, String path) =>
    t.widget<TextField>(_cell(path)).controller!.text;

bool _hasError(WidgetTester t, String path) {
  final d = t.widget<TextField>(_cell(path)).decoration!;
  return d.error != null || d.errorText != null;
}

Future<void> _type(WidgetTester t, String path, String text) async {
  await t.enterText(_cell(path), text);
  await t.pump();
}

/// Taps the header Save (the bottom one may sit under a snackbar).
Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save').first);
  await t.pumpAndSettle();
}

Map<String, dynamic> _lastPut(FakeApi api) => jsonDecode(
  jsonEncode(api.requests.lastWhere((r) => r.method == 'PUT').data),
) as Map<String, dynamic>;

const _discard = 'Discard changes?';
const _new = '/coach/workouts/library/new';

/// Library rows for the picker: `Squat` (e1) and `Lunge` (e3).
FakeResponse _library(RequestOptions _) => FakeResponse.json(
  200,
  exercisePageJson(
    items: [
      exerciseItemJson(id: 'e1', name: 'Squat'),
      exerciseItemJson(id: 'e3', name: 'Lunge', primary: 'GLUTES'),
    ],
  ),
);

/// The picker's + of the row showing [name].
Finder _plus(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
  matching: find.byTooltip('Add exercise'),
);

/// Opens the new-workout editor; POST creates `w7`, which then loads.
Future<FakeApi> _pumpNew(WidgetTester t) => pumpCoach(
  t,
  location: _new,
  exercises: _library,
  setup: (api) {
    final saved = workoutJson(
      id: 'w7',
      name: 'Leg day',
      exercises: [
        workoutExerciseJson(name: 'Squat', sets: [workoutSetJson(reps: 10)]),
      ],
    );
    api.on('POST', '/coach/workouts', (_) => FakeResponse.json(201, saved));
    api.on('GET', '/coach/workouts/w7', (_) => FakeResponse.json(200, saved));
  },
);

Future<void> _back(WidgetTester t) async {
  await t.tap(find.byTooltip('Back to workouts'));
  await t.pumpAndSettle();
}

Future<void> _menu(WidgetTester t, int card, String item) async {
  await t.tap(find.byTooltip('Show menu').at(card));
  await t.pumpAndSettle();
  await t.tap(find.text(item).last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('loads an existing workout into the fields and cards', (t) async {
    await _pump(t);
    expect(_text(t, 'name'), 'Push day');
    expect(_text(t, 'description'), 'Upper body');
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Quadriceps'), findsOneWidget);
    expect(find.text('2 exercises added'), findsOneWidget);
    expect(_text(t, 'exercises[0].restSeconds'), '90');
    expect(_text(t, 'exercises[0].sets[1].reps'), '8');
    expect(_text(t, 'exercises[0].sets[1].weightKg'), '60');
    expect(_text(t, 'exercises[0].sets[1].rpe'), '8');
    expect(_text(t, 'exercises[1].sets[0].reps'), '12');
    expect(find.text('Warm-up'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Duplicate'), findsOneWidget);
  });

  testWidgets('not found shows Workout not found and Back to workouts', (
    t,
  ) async {
    await _pump(t, get: (_) => FakeResponse.problem(404, 'WORKOUT_NOT_FOUND'));
    expect(find.text('Workout not found.'), findsOneWidget);
    await t.tap(find.text('Back to workouts'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
  });

  testWidgets('edit a reps cell and save sends the full request', (t) async {
    final api = await _pump(t);
    await _type(t, 'exercises[0].sets[0].reps', '6');
    await _save(t);
    expect(api.count('PUT', '/coach/workouts/w1'), 1);
    final body = _lastPut(api);
    expect(body['name'], 'Push day');
    expect(body['description'], 'Upper body');
    final exercises = body['exercises'] as List;
    expect([for (final e in exercises) e['exerciseId']], ['e1', 'e2']);
    expect(exercises[0]['restSeconds'], 90);
    final sets = exercises[0]['sets'] as List;
    expect(sets[0], containsPair('setType', 'WORKING'));
    expect(sets[0]['reps'], 6);
    expect(sets[0]['weightKg'], 60);
    expect(sets[0]['rpe'], isNull);
    expect(sets[1]['reps'], 8);
    expect(sets[1]['rpe'], 8);
    final second = (exercises[1]['sets'] as List).single as Map;
    expect(second['setType'], 'WARMUP');
    expect(second['reps'], 12);
    expect(second['weightKg'], 40);
    expect(find.text('Workout saved.'), findsOneWidget);
  });

  testWidgets('comma decimals in set cells', (t) async {
    final api = await _pump(t);
    await _type(t, 'exercises[0].sets[0].weightKg', '62,5');
    await _type(t, 'exercises[0].sets[0].rpe', '7,5');
    await _save(t);
    final set = ((_lastPut(api)['exercises'] as List)[0]['sets'] as List)[0];
    expect(set['weightKg'], 62.5);
    expect(set['rpe'], 7.5);

    await _type(t, 'exercises[0].sets[0].rpe', '7,3');
    await _save(t);
    expect(api.count('PUT', '/coach/workouts/w1'), 1);
    expect(find.textContaining(_outOfRange), findsOneWidget);
    expect(_hasError(t, 'exercises[0].sets[0].rpe'), isTrue);
    expect(_hasError(t, 'exercises[0].sets[0].weightKg'), isFalse);
  });

  testWidgets('add set copies the last row', (t) async {
    await _pump(t);
    await t.tap(find.text('Add set').first);
    await t.pumpAndSettle();
    expect(_text(t, 'exercises[0].sets[2].reps'), '8');
    expect(_text(t, 'exercises[0].sets[2].weightKg'), '60');
    expect(_text(t, 'exercises[0].sets[2].rpe'), '8');
    expect(
      find.byKey(const ValueKey('exercises[1].sets[1].reps')),
      findsNothing,
    );
  });

  testWidgets('remove set and remove exercise', (t) async {
    final api = await _pump(t);
    await t.tap(find.byTooltip('Remove set').first);
    await t.pumpAndSettle();
    expect(_text(t, 'exercises[0].sets[0].rpe'), '8');
    expect(
      find.byKey(const ValueKey('exercises[0].sets[1].reps')),
      findsNothing,
    );

    await _menu(t, 1, 'Remove exercise');
    expect(find.text('Bench Press'), findsNothing);
    expect(find.text('1 exercise added'), findsOneWidget);

    await _save(t);
    final exercises = _lastPut(api)['exercises'] as List;
    expect(exercises, hasLength(1));
    expect((exercises[0]['sets'] as List), hasLength(1));
  });

  testWidgets('group with next and ungroup show the superset label', (t) async {
    final api = await _pump(t);
    expect(find.text('Superset'), findsNothing);

    // The last card cannot be grouped with a next one.
    await t.tap(find.byTooltip('Show menu').at(1));
    await t.pumpAndSettle();
    expect(find.text('Group with next'), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();

    await _menu(t, 0, 'Group with next');
    expect(find.text('Superset'), findsOneWidget);
    await _menu(t, 1, 'Ungroup');
    expect(find.text('Superset'), findsNothing);

    await _menu(t, 0, 'Group with next');
    await _save(t);
    final grouped = _lastPut(api)['exercises'] as List;
    expect(grouped[0]['supersetGroup'], isNotNull);
    expect(grouped[1]['supersetGroup'], grouped[0]['supersetGroup']);
  });

  testWidgets('dragging the handle reorders the cards', (t) async {
    final api = await _pump(t);
    final handle = find.byTooltip('Drag to reorder').first;
    final gesture = await t.startGesture(t.getCenter(handle));
    await t.pump(const Duration(milliseconds: 50));
    for (var k = 0; k < 10; k++) {
      await gesture.moveBy(const Offset(0, 40));
      await t.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await t.pumpAndSettle();
    await _save(t);
    final exercises = _lastPut(api)['exercises'] as List;
    expect([for (final e in exercises) e['exerciseId']], ['e2', 'e1']);
  });

  testWidgets('collapse all folds every card to one line', (t) async {
    await _pump(t);
    await t.tap(find.text('Collapse all'));
    await t.pumpAndSettle();
    expect(find.text('Back Squat · 2 sets'), findsOneWidget);
    expect(find.text('Bench Press · 1 set'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('exercises[0].sets[0].reps')),
      findsNothing,
    );
    expect(find.text('Add set'), findsNothing);

    await t.tap(find.text('Expand all'));
    await t.pumpAndSettle();
    expect(_text(t, 'exercises[0].sets[0].reps'), '8');
  });

  testWidgets('server field errors land on the right cell', (t) async {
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
    expect(find.textContaining(_outOfRange), findsOneWidget);
    expect(_hasError(t, 'exercises[0].sets[1].reps'), isTrue);
    expect(_hasError(t, 'exercises[0].sets[0].reps'), isFalse);

    // Editing the cell clears its error.
    await _type(t, 'exercises[0].sets[1].reps', '9');
    expect(find.textContaining(_outOfRange), findsNothing);
    expect(_hasError(t, 'exercises[0].sets[1].reps'), isFalse);
  });

  testWidgets('save is disabled while saving', (t) async {
    final pending = Completer<FakeResponse>();
    final api = await _pump(t, put: (_) => pending.future);
    await t.tap(find.widgetWithText(FilledButton, 'Save').last);
    await t.pump();
    for (final b in t.widgetList<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    )) {
      expect(b.onPressed, isNull);
    }
    await t.tap(
      find.widgetWithText(FilledButton, 'Save').last,
      warnIfMissed: false,
    );
    await t.pump();
    pending.complete(FakeResponse.json(200, _workout()));
    await t.pumpAndSettle();
    expect(api.count('PUT', '/coach/workouts/w1'), 1);
    expect(
      t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save').last)
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('delete from the editor asks and goes back to the list', (
    t,
  ) async {
    final api = await _pump(
      t,
      more: (api) => api.on(
        'DELETE',
        '/coach/workouts/w1',
        (_) => FakeResponse.empty(204),
      ),
    );
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete workout?'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/workouts/w1'), 1);
    expect(currentLocation(t), _list);
    expect(find.text('Workout deleted.'), findsOneWidget);
  });

  testWidgets('duplicate from the editor opens the copy', (t) async {
    final api = await _pump(
      t,
      more: (api) {
        api.on(
          'POST',
          '/coach/workouts/w1/duplicate',
          (_) => FakeResponse.json(
            201,
            workoutJson(id: 'w9', name: 'Push day (copy)'),
          ),
        );
        api.on(
          'GET',
          '/coach/workouts/w9',
          (_) => FakeResponse.json(
            200,
            workoutJson(id: 'w9', name: 'Push day (copy)'),
          ),
        );
      },
    );
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/coach/workouts/w1/duplicate'), 1);
    expect(currentLocation(t), '/coach/workouts/library/w9');
    expect(find.text('Copy created.'), findsOneWidget);
    expect(_text(t, 'name'), 'Push day (copy)');
  });

  testWidgets('deleted exercise shows the Deleted mark', (t) async {
    final api = await _pump(
      t,
      workout: _workout(
        exercises: [workoutExerciseJson(exerciseId: 'gone', deleted: true)],
      ),
    );
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('Deleted'), findsOneWidget);
    // It is kept and re-saved as is.
    await _save(t);
    final exercises = _lastPut(api)['exercises'] as List;
    expect(exercises.single['exerciseId'], 'gone');
    expect(find.text('Workout saved.'), findsOneWidget);
  });

  testWidgets('at 390 px the sets table stays one row per set', (t) async {
    await _pump(t, size: const Size(390, 844));
    expect(t.takeException(), isNull);
    double top(String path) => t.getTopLeft(_cell(path)).dy;
    final row0 = top('exercises[0].sets[0].reps');
    expect(top('exercises[0].sets[0].weightKg'), row0);
    expect(top('exercises[0].sets[0].rpe'), row0);
    expect(top('exercises[0].sets[1].reps'), greaterThan(row0));
    expect(
      t.getTopLeft(_cell('exercises[0].sets[0].weightKg')).dx,
      greaterThan(t.getTopLeft(_cell('exercises[0].sets[0].reps')).dx),
    );
  });

  testWidgets('a field error without a cell shows a snackbar', (t) async {
    await _pump(
      t,
      put: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'exercises[0].sets[1]', 'code': 'OUT_OF_RANGE'},
        ],
      ),
    );
    await _save(t);
    expect(find.text(_outOfRange), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(_hasError(t, 'exercises[0].sets[1].reps'), isFalse);
  });

  testWidgets('wide layout shows the panel, narrow shows Add exercise', (
    t,
  ) async {
    await _pump(t);
    expect(find.byKey(const ValueKey('exercise-picker')), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Add exercise'), findsNothing);

    t.view.physicalSize = const Size(390, 844);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byKey(const ValueKey('exercise-picker')), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Add exercise'), findsOneWidget);
  });

  testWidgets('the sheet stays open for several adds', (t) async {
    final api = await _pump(
      t,
      size: const Size(390, 844),
      more: (api) => api.on('GET', '/coach/exercises', _library),
    );
    await t.tap(find.widgetWithText(OutlinedButton, 'Add exercise'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Exercise library'), findsOneWidget);

    await t.tap(_plus('Squat'));
    await t.pumpAndSettle();
    await t.tap(_plus('Lunge'));
    await t.pumpAndSettle();
    expect(find.text('Exercise library'), findsOneWidget);
    expect(find.text('4 exercises added'), findsWidgets);

    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('exercise-picker')), findsNothing);
    await _save(t);
    final exercises = _lastPut(api)['exercises'] as List;
    expect(
      [for (final e in exercises) e['exerciseId']],
      ['e1', 'e2', 'e1', 'e3'],
    );
    expect((exercises[3]['sets'] as List).single, {
      'setType': 'WORKING',
      'reps': 10,
      'weightKg': null,
      'rpe': null,
    });
  });

  testWidgets('back with changes asks; Keep editing stays; Discard leaves', (
    t,
  ) async {
    await _pump(t);
    await _type(t, 'name', 'Pull day');
    await _back(t);
    expect(find.text(_discard), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _editor);
    expect(_text(t, 'name'), 'Pull day');

    // Cancel goes the same way.
    await t.tap(find.widgetWithText(TextButton, 'Cancel'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsOneWidget);
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
  });

  testWidgets('sidebar link with changes asks', (t) async {
    await _pump(t);
    await _type(t, 'exercises[0].sets[0].reps', '6');
    await t.tap(find.text('Clients'));
    await t.pumpAndSettle();
    expect(find.text(_discard), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _editor);

    await t.tap(find.text('Clients'));
    await t.pumpAndSettle();
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients');
  });

  testWidgets('no changes leaves without asking', (t) async {
    await _pump(t);
    // An edit that is undone is no change.
    await _type(t, 'name', 'Pull day');
    await _type(t, 'name', 'Push day');
    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _list);
  });

  testWidgets('after saving an existing workout leaving does not ask', (
    t,
  ) async {
    await _pump(t);
    await _type(t, 'exercises[0].sets[0].reps', '6');
    await _save(t);
    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _list);
  });

  testWidgets('saving a new workout replaces the URL with its id', (t) async {
    final api = await _pumpNew(t);
    await t.tap(_plus('Squat'));
    await t.pumpAndSettle();
    await _type(t, 'name', 'Leg day');
    await _save(t);
    expect(api.count('POST', '/coach/workouts'), 1);
    final body = jsonDecode(
      jsonEncode(api.requests.lastWhere((r) => r.method == 'POST').data),
    ) as Map<String, dynamic>;
    expect(body['name'], 'Leg day');
    expect((body['exercises'] as List).single['exerciseId'], 'e1');
    expect(currentLocation(t), '/coach/workouts/library/w7');
    expect(_text(t, 'name'), 'Leg day');
  });

  testWidgets('saving a new workout does not ask to discard', (t) async {
    await _pumpNew(t);
    await t.tap(_plus('Squat'));
    await t.pumpAndSettle();
    await _type(t, 'name', 'Leg day');
    await _save(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), '/coach/workouts/library/w7');

    // The reloaded workout is not "changed" either.
    await _back(t);
    expect(find.text(_discard), findsNothing);
    expect(currentLocation(t), _list);
  });

  testWidgets('edits typed while a new workout saves are kept and guarded', (
    t,
  ) async {
    final pending = Completer<FakeResponse>();
    final api = await _pumpNew(t);
    api.on('POST', '/coach/workouts', (_) => pending.future);
    await t.tap(_plus('Squat'));
    await t.pumpAndSettle();
    await _type(t, 'name', 'Leg day');
    await t.tap(find.widgetWithText(FilledButton, 'Save').first);
    await t.pump();
    await _type(t, 'name', 'Leg day 2');
    pending.complete(
      FakeResponse.json(
        201,
        workoutJson(
          id: 'w7',
          name: 'Leg day',
          exercises: [
            workoutExerciseJson(
              name: 'Squat',
              sets: [workoutSetJson(reps: 10)],
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/library/w7');
    expect(_text(t, 'name'), 'Leg day 2');
    await _back(t);
    expect(find.text(_discard), findsOneWidget);
    expect(currentLocation(t), '/coach/workouts/library/w7');
  });
}
