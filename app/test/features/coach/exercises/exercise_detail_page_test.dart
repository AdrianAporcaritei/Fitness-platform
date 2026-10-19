import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

void main() {
  Future<FakeApi> open(
    WidgetTester t,
    Map<String, dynamic> exercise, {
    FakeHandler? duplicate,
    FakeHandler? delete,
  }) async {
    // pumpCoach builds the FakeApi itself; register handlers through a
    // router-free first pump on the list, then navigate to the detail page.
    final api = await pumpCoach(t, location: Routes.coachExercises);
    api.on(
      'GET',
      '/coach/exercises/e1',
      (_) => FakeResponse.json(200, exercise),
    );
    if (duplicate != null) {
      api.on('POST', '/coach/exercises/e1/duplicate', duplicate);
    }
    if (delete != null) api.on('DELETE', '/coach/exercises/e1', delete);
    appContainer(t).read(routerProvider).go(Routes.coachExercise('e1'));
    await t.pumpAndSettle();
    return api;
  }

  testWidgets('global exercise shows Duplicate only', (t) async {
    await open(t, exerciseJson());
    expect(find.text('Back Squat'), findsWidgets);
    expect(find.text('Quadriceps'), findsOneWidget);
    expect(find.text('Glutes'), findsOneWidget);
    expect(find.text('Barbell'), findsOneWidget);
    expect(find.text('No video or image yet.'), findsOneWidget);
    expect(find.textContaining('Squat down.'), findsOneWidget);
    expect(find.text('Duplicate'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('my exercise shows Edit and Delete', (t) async {
    await open(t, exerciseJson(scope: 'MINE', instructions: ''));
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('No instructions yet.'), findsOneWidget);
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachExerciseEdit('e1'));
  });

  testWidgets('Delete asks, deletes, returns to the list with a snackbar', (
    t,
  ) async {
    final api = await open(
      t,
      exerciseJson(scope: 'MINE'),
      delete: (_) => FakeResponse.empty(204),
    );
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete this exercise?'), findsOneWidget);
    await t.tap(find.text('Delete').last);
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/exercises/e1'), 1);
    expect(currentLocation(t), Routes.coachExercises);
    expect(find.text('Exercise deleted.'), findsOneWidget);
  });

  testWidgets('Duplicate opens the copy once, even on double tap', (t) async {
    final api = await open(
      t,
      exerciseJson(),
      duplicate: (_) => FakeResponse.json(
        201,
        exerciseJson(id: 'e9', name: 'Back Squat (copy)', scope: 'MINE'),
      ),
    );
    api.on(
      'GET',
      '/coach/exercises/e9',
      (_) => FakeResponse.json(
        200,
        exerciseJson(id: 'e9', name: 'Back Squat (copy)', scope: 'MINE'),
      ),
    );
    await t.tap(find.text('Duplicate'));
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/coach/exercises/e1/duplicate'), 1);
    expect(currentLocation(t), Routes.coachExercise('e9'));
  });

  testWidgets('my deleted exercise shows the deleted note and no actions', (
    t,
  ) async {
    await open(t, exerciseJson(scope: 'MINE', deleted: true));
    expect(find.textContaining('This exercise was deleted.'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Duplicate'), findsNothing);
  });

  testWidgets('unknown exercise shows not found with a link to the list', (
    t,
  ) async {
    final api = await pumpCoach(t, location: Routes.coachExercises);
    api.on(
      'GET',
      '/coach/exercises/e1',
      (_) => FakeResponse.problem(404, 'EXERCISE_NOT_FOUND'),
    );
    appContainer(t).read(routerProvider).go(Routes.coachExercise('e1'));
    await t.pumpAndSettle();
    expect(
      find.text('This exercise does not exist or is not available to you.'),
      findsOneWidget,
    );
    await t.tap(find.text('Back to exercises'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachExercises);
  });

  testWidgets('a failed delete shows the message and stays on the detail', (
    t,
  ) async {
    final api = await open(
      t,
      exerciseJson(scope: 'MINE'),
      delete: (_) => FakeResponse.problem(403, 'EXERCISE_READ_ONLY'),
    );
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete').last);
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/exercises/e1'), 1);
    expect(
      find.text(
        'Library exercises cannot be changed. Duplicate it to make your own copy.',
      ),
      findsOneWidget,
    );
    expect(currentLocation(t), Routes.coachExercise('e1'));
  });

  testWidgets('cancelling the delete dialog sends no request', (t) async {
    final api = await open(
      t,
      exerciseJson(scope: 'MINE'),
      delete: (_) => FakeResponse.empty(204),
    );
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/coach/exercises/e1'), 0);
    expect(currentLocation(t), Routes.coachExercise('e1'));
  });
}
