import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

void main() {
  Future<FakeApi> open(WidgetTester t, String location) async {
    t.view.physicalSize = const Size(1200, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final api = await pumpCoach(t, location: Routes.coachExercises);
    return api;
  }

  Future<void> go(WidgetTester t, String location) async {
    appContainer(t).read(routerProvider).go(location);
    await t.pumpAndSettle();
  }

  Future<void> pickDropdown(WidgetTester t, String field, String option) async {
    final dropdown = field == 'Equipment'
        ? find.byType(DropdownButtonFormField<Equipment?>)
        : find.byType(DropdownButtonFormField<MuscleGroup>);
    await t.tap(dropdown);
    await t.pumpAndSettle();
    await t.tap(find.text(option).last);
    await t.pumpAndSettle();
  }

  Map<String, dynamic> body(FakeApi api, String method) => jsonDecode(
    api.requests.lastWhere((r) => r.method == method).data is String
        ? api.requests.lastWhere((r) => r.method == method).data as String
        : jsonEncode(api.requests.lastWhere((r) => r.method == method).data),
  ) as Map<String, dynamic>;

  testWidgets('creates an exercise and opens it', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.json(201, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    api.on(
      'GET',
      '/coach/exercises/e9',
      (_) => FakeResponse.json(200, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    await go(t, Routes.coachExerciseNew);
    expect(find.text('New exercise'), findsWidgets);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), '  Lunge ');
    await pickDropdown(t, 'Primary muscle group', 'Quadriceps');
    await t.tap(find.widgetWithText(FilterChip, 'Glutes'));
    await t.pump();
    await pickDropdown(t, 'Equipment', 'Dumbbell');
    await t.enterText(
      find.widgetWithText(TextFormField, 'Instructions'),
      'Step forward.',
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(body(api, 'POST'), {
      'name': 'Lunge',
      'primaryMuscleGroup': 'QUADRICEPS',
      'secondaryMuscleGroups': ['GLUTES'],
      'equipment': 'DUMBBELL',
      'instructions': 'Step forward.',
    });
    expect(currentLocation(t), Routes.coachExercise('e9'));
  });

  testWidgets('name is required locally', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    await go(t, Routes.coachExerciseNew);
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), '   ');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(api.count('POST', '/coach/exercises'), 0);
  });

  testWidgets('primary is hidden from secondary and dropped from it', (
    t,
  ) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.json(201, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    api.on(
      'GET',
      '/coach/exercises/e9',
      (_) => FakeResponse.json(200, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lunge');
    await pickDropdown(t, 'Primary muscle group', 'Quadriceps');
    await t.tap(find.widgetWithText(FilterChip, 'Glutes'));
    await t.pump();
    expect(find.widgetWithText(FilterChip, 'Quadriceps'), findsNothing);
    await pickDropdown(t, 'Primary muscle group', 'Glutes');
    expect(find.widgetWithText(FilterChip, 'Glutes'), findsNothing);
    expect(find.widgetWithText(FilterChip, 'Quadriceps'), findsOneWidget);
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(body(api, 'POST')['secondaryMuscleGroups'], isEmpty);
  });

  testWidgets('equipment None sends null', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.json(201, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    api.on(
      'GET',
      '/coach/exercises/e9',
      (_) => FakeResponse.json(200, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lunge');
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await pickDropdown(t, 'Equipment', 'Dumbbell');
    await pickDropdown(t, 'Equipment', 'No equipment');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(body(api, 'POST')['equipment'], isNull);
  });

  testWidgets('server field errors appear on the fields', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {
            'field': 'secondaryMuscleGroups',
            'code': 'SECONDARY_INCLUDES_PRIMARY',
          },
        ],
      ),
    );
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lunge');
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(
      find.text('The secondary groups cannot include the primary group.'),
      findsOneWidget,
    );
    expect(currentLocation(t), Routes.coachExerciseNew);
  });

  testWidgets('edit loads the exercise and sends PUT', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    var current = exerciseJson(scope: 'MINE');
    api.on(
      'GET',
      '/coach/exercises/e1',
      (_) => FakeResponse.json(200, current),
    );
    api.on('PUT', '/coach/exercises/e1', (_) {
      current = exerciseJson(scope: 'MINE', name: 'Squat v2');
      return FakeResponse.json(200, current);
    });
    await go(t, Routes.coachExerciseEdit('e1'));
    expect(find.text('Edit exercise'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'Back Squat'), findsOneWidget);
    expect(find.text('Stand tall.\nSquat down.'), findsOneWidget);
    await t.enterText(
      find.widgetWithText(TextFormField, 'Back Squat'),
      'Squat v2',
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(api.count('PUT', '/coach/exercises/e1'), 1);
    final sent = body(api, 'PUT');
    expect(sent['name'], 'Squat v2');
    expect(sent['primaryMuscleGroup'], 'QUADRICEPS');
    expect(sent['secondaryMuscleGroups'], ['GLUTES']);
    expect(sent['equipment'], 'BARBELL');
    expect(currentLocation(t), Routes.coachExercise('e1'));
    expect(find.text('Squat v2'), findsWidgets);
  });

  testWidgets('double tap on Save sends one request', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.json(201, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    api.on(
      'GET',
      '/coach/exercises/e9',
      (_) => FakeResponse.json(200, exerciseJson(id: 'e9', scope: 'MINE')),
    );
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lunge');
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await t.tap(find.text('Save'));
    await t.tap(find.text('Save'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(api.count('POST', '/coach/exercises'), 1);
  });

  testWidgets('editing a field clears its stale server error', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'POST',
      '/coach/exercises',
      (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {
            'field': 'secondaryMuscleGroups',
            'code': 'SECONDARY_INCLUDES_PRIMARY',
          },
        ],
      ),
    );
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lunge');
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    const msg = 'The secondary groups cannot include the primary group.';
    expect(find.text(msg), findsOneWidget);
    await pickDropdown(t, 'Primary muscle group', 'Back');
    expect(find.text(msg), findsNothing);
  });

  testWidgets('a name over 120 characters is rejected locally', (t) async {
    final api = await open(t, Routes.coachExerciseNew);
    await go(t, Routes.coachExerciseNew);
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'x' * 121);
    await pickDropdown(t, 'Primary muscle group', 'Chest');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Too long'), findsOneWidget);
    expect(api.count('POST', '/coach/exercises'), 0);
  });

  testWidgets('a 403 on save shows the banner and stays on the form', (
    t,
  ) async {
    final api = await open(t, Routes.coachExerciseNew);
    api.on(
      'PUT',
      '/coach/exercises/e1',
      (_) => FakeResponse.problem(403, 'EXERCISE_READ_ONLY'),
    );
    api.on(
      'GET',
      '/coach/exercises/e1',
      (_) => FakeResponse.json(200, exerciseJson(scope: 'MINE')),
    );
    await go(t, Routes.coachExerciseEdit('e1'));
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Library exercises cannot be changed. Duplicate it to make your own copy.',
      ),
      findsOneWidget,
    );
    expect(currentLocation(t), Routes.coachExerciseEdit('e1'));
  });

  for (final entry in {
    'global': exerciseJson(),
    'deleted': exerciseJson(scope: 'MINE', deleted: true),
  }.entries) {
    testWidgets('editing a ${entry.key} exercise shows not found', (t) async {
      final api = await open(t, Routes.coachExerciseNew);
      api.on(
        'GET',
        '/coach/exercises/e1',
        (_) => FakeResponse.json(200, entry.value),
      );
      await go(t, Routes.coachExerciseEdit('e1'));
      expect(
        find.text('This exercise does not exist or is not available to you.'),
        findsOneWidget,
      );
      expect(find.text('Save'), findsNothing);
    });
  }
}
