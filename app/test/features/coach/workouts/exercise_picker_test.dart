import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _new = '/coach/workouts/library/new';

/// Two pages of library rows: `Exercise 0` … `Exercise 24`.
FakeResponse _rows(RequestOptions r) {
  final page = int.tryParse('${r.queryParameters['page'] ?? 0}') ?? 0;
  const total = 25;
  final first = page * 20;
  final last = (first + 20).clamp(0, total);
  return FakeResponse.json(
    200,
    exercisePageJson(
      page: page,
      totalItems: total,
      items: [
        for (var k = first; k < last; k++)
          exerciseItemJson(id: 'x$k', name: 'Exercise $k'),
      ],
    ),
  );
}

Map<String, dynamic> _lastQuery(FakeApi api) => lastExerciseQuery(api);

Finder _plus(String name) => find.descendant(
  of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
  matching: find.byTooltip('Add exercise'),
);

void main() {
  testWidgets('search and filters query the exercise list', (t) async {
    final api = await pumpCoach(t, location: _new, exercises: _rows);
    expect(find.text('Exercise library'), findsOneWidget);
    expect(find.text('Exercise 0'), findsOneWidget);

    await t.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('exercise-picker')),
        matching: find.byType(TextField),
      ),
      'squat',
    );
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'squat');

    await t.tap(find.byType(DropdownButtonFormField<MuscleGroup?>));
    await t.pumpAndSettle();
    await t.tap(find.text('Glutes').last);
    await t.pumpAndSettle();
    expect(_lastQuery(api)['muscle'], 'GLUTES');
    expect(_lastQuery(api)['q'], 'squat');

    await t.tap(find.byType(DropdownButtonFormField<Equipment?>));
    await t.pumpAndSettle();
    await t.tap(find.text('Barbell').last);
    await t.pumpAndSettle();
    expect(_lastQuery(api)['equipment'], 'BARBELL');

    await t.tap(find.text('My exercises'));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['scope'], 'MINE');
    expect(_lastQuery(api)['muscle'], 'GLUTES');
    // Kept in the picker, not in the URL.
    expect(currentLocation(t), _new);
  });

  testWidgets('load more appends the next page', (t) async {
    final api = await pumpCoach(t, location: _new, exercises: _rows);
    final list = find.descendant(
      of: find.descendant(
        of: find.byKey(const ValueKey('exercise-picker')),
        matching: find.byType(ListView),
      ),
      matching: find.byType(Scrollable),
    );
    Future<void> scrollTo(String text, double delta) =>
        t.scrollUntilVisible(find.text(text), delta, scrollable: list);

    await scrollTo('Load more', 200);
    expect(find.text('Exercise 19'), findsOneWidget);
    expect(find.text('Exercise 20'), findsNothing);
    expect(api.count('GET', '/coach/exercises'), 1);

    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['page'], 1);
    await scrollTo('Exercise 24', 200);
    // The last page: nothing more to load.
    expect(find.text('Load more'), findsNothing);
    // The first page is still there, above.
    await scrollTo('Exercise 0', -200);
  });

  testWidgets('plus adds the exercise with one working set of 10', (t) async {
    await pumpCoach(t, location: _new, exercises: _rows);
    expect(find.text('No exercises added'), findsOneWidget);
    await t.tap(_plus('Exercise 3'));
    await t.pumpAndSettle();
    expect(find.text('1 exercise added'), findsOneWidget);
    final reps = find.descendant(
      of: find.byKey(const ValueKey('exercises[0].sets[0].reps')),
      matching: find.byType(TextField),
    );
    expect(t.widget<TextField>(reps).controller!.text, '10');
    expect(
      find.byKey(const ValueKey('exercises[0].sets[1].reps')),
      findsNothing,
    );
    expect(find.text('Working'), findsOneWidget);
    // The card shows the exercise's name (and the row stays in the panel).
    expect(find.text('Exercise 3'), findsNWidgets(2));
  });
}
