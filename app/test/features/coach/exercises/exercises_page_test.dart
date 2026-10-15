import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _list = '/coach/workouts/exercises';

FakeResponse _rows(_) => FakeResponse.json(
  200,
  exercisePageJson(
    items: [
      exerciseItemJson(id: 'e1', name: 'Back Squat'),
      exerciseItemJson(
        id: 'e2',
        name: 'Hip Thrust',
        primary: 'GLUTES',
        secondary: [],
        equipment: null,
        scope: 'MINE',
      ),
    ],
  ),
);

void main() {
  testWidgets('shows rows with muscle, equipment and Mine badge', (t) async {
    final api = await pumpCoach(t, location: _list, exercises: _rows);
    api.on(
      'GET',
      '/coach/exercises/e1',
      (_) => FakeResponse.json(200, exerciseJson()),
    );
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.text('Hip Thrust'), findsOneWidget);
    expect(find.text('Quadriceps'), findsOneWidget);
    expect(find.text('Barbell'), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);

    await t.tap(find.text('Back Squat'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/exercises/e1');
  });

  testWidgets('search is debounced and goes into the URL', (t) async {
    final api = await pumpCoach(t, location: _list, exercises: _rows);
    await t.enterText(find.byType(TextField), 'squat');
    await t.pump(const Duration(milliseconds: 100));
    expect(lastExerciseQuery(api).containsKey('q'), isFalse);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(lastExerciseQuery(api)['q'], 'squat');
    expect(currentLocation(t), '$_list?q=squat');
  });

  testWidgets('muscle, equipment and scope filters reach the API', (t) async {
    final api = await pumpCoach(t, location: _list, exercises: _rows);

    await t.tap(find.byType(DropdownButtonFormField<MuscleGroup?>));
    await t.pumpAndSettle();
    await t.tap(find.text('Glutes').last);
    await t.pumpAndSettle();
    expect(lastExerciseQuery(api)['muscle'], 'GLUTES');

    await t.tap(find.byType(DropdownButtonFormField<Equipment?>));
    await t.pumpAndSettle();
    await t.tap(find.text('Barbell').last);
    await t.pumpAndSettle();
    expect(lastExerciseQuery(api)['equipment'], 'BARBELL');

    await t.tap(find.text('My exercises'));
    await t.pumpAndSettle();
    expect(lastExerciseQuery(api)['scope'], 'MINE');
    expect(currentLocation(t), contains('scope=mine'));
  });

  testWidgets('empty library and empty filtered result', (t) async {
    await pumpCoach(t, location: _list);
    expect(find.text('You have no exercises yet.'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('empty filtered result offers to clear the filters', (t) async {
    final api = await pumpCoach(t, location: '$_list?q=zzz');
    expect(find.text('No exercises match your filters.'), findsOneWidget);
    await t.tap(find.text('Clear filters'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
    expect(lastExerciseQuery(api).containsKey('q'), isFalse);
  });

  testWidgets('error shows Retry, which reloads', (t) async {
    var fail = true;
    final api = await pumpCoach(
      t,
      location: _list,
      exercises: (r) =>
          fail ? FakeResponse.problem(500, 'INTERNAL_ERROR') : _rows(r),
    );
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Back Squat'), findsOneWidget);
    expect(api.count('GET', '/coach/exercises'), 2);
  });

  testWidgets('pagination moves to the next page', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      exercises: (r) {
        final page = int.parse('${r.queryParameters['page'] ?? 0}');
        return FakeResponse.json(
          200,
          exercisePageJson(
            items: [exerciseItemJson(id: 'p$page', name: 'Row $page')],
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
    expect(lastExerciseQuery(api)['page'], 1);
    expect(currentLocation(t), '$_list?page=2');
  });

  testWidgets('fits a phone-width screen', (t) async {
    await pumpCoach(
      t,
      location: _list,
      exercises: _rows,
      size: const Size(390, 844),
    );
    expect(find.text('Back Squat'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
