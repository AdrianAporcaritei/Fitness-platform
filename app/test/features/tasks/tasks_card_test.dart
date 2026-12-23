import 'package:ana_fit_lab/features/tasks/tasks_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import 'tasks_test_support.dart';

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(TasksCard), matching: f);

void main() {
  testWidgets('client card hidden when nothing is open', (t) async {
    await openAsClient(t, '/home');
    expect(find.byType(TasksCard), findsOneWidget);
    expect(_inCard(find.text('Tasks')), findsNothing);
  });

  testWidgets('client card shows at most 5 and See all (N)', (t) async {
    await openAsClient(
      t,
      '/home',
      open: () => [
        for (var i = 1; i <= 7; i++) taskJson(id: 't$i', title: 'Task $i'),
      ],
    );
    expect(_inCard(find.byType(Checkbox)), findsNWidgets(5));
    expect(_inCard(find.text('Task 5')), findsOneWidget);
    expect(_inCard(find.text('Task 6')), findsNothing);
    expect(_inCard(find.text('Add task')), findsNothing);
    await t.tap(_inCard(find.text('See all (7)')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/tasks');
  });

  testWidgets('ticking removes the row and shows Marked as done', (t) async {
    var open = [
      taskJson(id: 't1', title: 'First'),
      taskJson(id: 't2', title: 'Second'),
    ];
    final api = await openAsClient(
      t,
      '/home',
      open: () => open,
      more: (api) => api.on('PUT', '/clients/$me/tasks/t1/done', (_) {
        open = [open[1]];
        return FakeResponse.json(200, taskJson(status: 'DONE'));
      }),
    );
    await t.tap(_inCard(find.byType(Checkbox)).first);
    await t.pumpAndSettle();
    expect(api.count('PUT', '/clients/$me/tasks/t1/done'), 1);
    expect(_inCard(find.text('First')), findsNothing);
    expect(_inCard(find.text('Second')), findsOneWidget);
    expect(find.text('Marked as done'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    // The snackbar goes away by itself.
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(find.text('Marked as done'), findsNothing);
  });

  testWidgets('undo from snackbar restores task', (t) async {
    var open = [taskJson(title: 'Only one')];
    final api = await openAsClient(
      t,
      '/home',
      open: () => open,
      more: (api) {
        api.on('PUT', '/clients/$me/tasks/t1/done', (_) {
          open = [];
          return FakeResponse.json(200, taskJson(status: 'DONE'));
        });
        api.on('DELETE', '/clients/$me/tasks/t1/done', (_) {
          open = [taskJson(title: 'Only one')];
          return FakeResponse.json(200, taskJson());
        });
      },
    );
    await t.tap(_inCard(find.byType(Checkbox)));
    await t.pumpAndSettle();
    // The card is gone with its last task; Undo still works.
    expect(_inCard(find.text('Tasks')), findsNothing);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/$me/tasks/t1/done'), 1);
    expect(_inCard(find.text('Only one')), findsOneWidget);
  });

  testWidgets('a failed tick shows the error and reloads', (t) async {
    var open = [taskJson(title: 'Gone')];
    await openAsClient(
      t,
      '/home',
      open: () => open,
      more: (api) => api.on('PUT', '/clients/$me/tasks/t1/done', (_) {
        open = [];
        return FakeResponse.problem(409, 'TASK_NOT_OPEN');
      }),
    );
    await t.tap(_inCard(find.byType(Checkbox)));
    await t.pumpAndSettle();
    expect(find.text('This task is no longer open.'), findsOneWidget);
    expect(_inCard(find.text('Gone')), findsNothing);
  });

  testWidgets('a task that is not editable cannot be ticked', (t) async {
    await openAsClient(t, '/home', open: () => [taskJson(editable: false)]);
    expect(
      t.widget<Checkbox>(_inCard(find.byType(Checkbox))).onChanged,
      isNull,
    );
  });

  testWidgets('coach card shows Add task only when the coach can write', (
    t,
  ) async {
    await openClient(
      t,
      more: (api) => tasksRoutes(api, 'c1', open: () => [taskJson()]),
    );
    expect(_inCard(find.text('Tasks')), findsOneWidget);
    expect(_inCard(find.text('Book a blood test')), findsOneWidget);
    expect(_inCard(find.byType(Checkbox)), findsNothing);
    expect(_inCard(find.text('Add task')), findsOneWidget);
    await t.tap(_inCard(find.text('See all (1)')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1/tasks');
  });

  testWidgets('paused coach card has no Add task', (t) async {
    await openClient(
      t,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
    );
    expect(_inCard(find.text('No open tasks')), findsOneWidget);
    expect(_inCard(find.text('Add task')), findsNothing);
    expect(_inCard(find.text('See all (0)')), findsOneWidget);
  });
}
