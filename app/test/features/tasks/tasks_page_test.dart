import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/tasks/task_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'tasks_test_support.dart';

const _note = 'You can tick tasks while your coach relationship is active.';

Map<String, Object?> _done(String id, String title, {bool editable = false}) =>
    taskJson(
      id: id,
      title: title,
      status: 'DONE',
      completedAt: '2026-10-09T10:00:00Z',
      editable: editable,
    );

void main() {
  testWidgets('open then history, Load more appends', (t) async {
    final history = [for (var i = 1; i <= 21; i++) _done('d$i', 'Closed $i')];
    await openCoachTasks(
      t,
      open: () => [
        taskJson(
          title: 'Open one',
          description: 'Fasting',
          dueDate: '2026-12-25',
        ),
      ],
      history: () => history,
    );
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Fasting'), findsOneWidget);
    expect(find.text('Due Fri, Dec 25'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Open')).dy,
      lessThan(t.getTopLeft(find.text('History')).dy),
    );
    expect(find.text('Done on Fri, Oct 9'), findsNWidgets(20));
    expect(find.text('Closed 21'), findsNothing);
    await t.scrollUntilVisible(find.text('Load more'), 300);
    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Closed 21'), 300);
    expect(find.text('Closed 21'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('empty lists and cancelled label', (t) async {
    await openCoachTasks(
      t,
      history: () => [taskJson(status: 'CANCELLED', editable: false)],
    );
    expect(find.text('No open tasks'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('client sees who cancelled a task', (t) async {
    await openAsClient(
      t,
      '/tasks',
      history: () => [taskJson(status: 'CANCELLED', editable: false)],
    );
    // The default has no current coach, so "From" would show on other rows.
    expect(find.text('Cancelled by Ion Pop'), findsOneWidget);
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('From Ion Pop'), findsNothing);
  });

  testWidgets('coach sees Cancelled, plus From for a former coach', (t) async {
    await openCoachTasks(
      t,
      history: () => [taskJson(status: 'CANCELLED', editable: false)],
    );
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('From Ion Pop'), findsOneWidget);
    expect(find.textContaining('Cancelled by'), findsNothing);
  });

  testWidgets('overdue row shows Overdue in the error colour', (t) async {
    await openCoachTasks(
      t,
      open: () => [taskJson(dueDate: '2025-10-01', overdue: true)],
    );
    expect(find.text('Due Wed, Oct 1, 2025'), findsOneWidget);
    final label = t.widget<Text>(find.text('Overdue'));
    expect(label.style?.color, AppTokens.errorText);
  });

  testWidgets('client checkboxes disabled and note shown when not editable', (
    t,
  ) async {
    await openAsClient(
      t,
      '/tasks',
      open: () => [taskJson(editable: false)],
      history: () => [_done('d1', 'Closed')],
    );
    expect(find.text(_note), findsOneWidget);
    final boxes = t.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes.map((b) => b.value), [false, true]);
    expect(boxes.map((b) => b.onChanged), [null, null]);
  });

  testWidgets("a former coach's done task brings no note", (t) async {
    await openAsClient(
      t,
      '/tasks',
      open: () => [taskJson()],
      history: () => [_done('d1', 'Closed')],
    );
    expect(find.text(_note), findsNothing);
  });

  testWidgets('a cancelled task alone brings no note', (t) async {
    await openAsClient(
      t,
      '/tasks',
      open: () => [taskJson()],
      history: () => [taskJson(id: 'x', status: 'CANCELLED', editable: false)],
    );
    expect(find.text(_note), findsNothing);
  });

  testWidgets('client undoes a done task from history', (t) async {
    var done = true;
    final api = await openAsClient(
      t,
      '/tasks',
      open: () => done ? [] : [taskJson(id: 'd1', title: 'Closed')],
      history: () => done ? [_done('d1', 'Closed', editable: true)] : [],
      more: (api) => api.on('DELETE', '/clients/$me/tasks/d1/done', (_) {
        done = false;
        return FakeResponse.json(200, taskJson(id: 'd1'));
      }),
    );
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/$me/tasks/d1/done'), 1);
    expect(t.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('coach taps own editable task opens edit dialog; others do '
      'nothing', (t) async {
    await openCoachTasks(
      t,
      open: () => [
        taskJson(id: 'mine', title: 'Mine', coach: meAuthor()),
        taskJson(id: 'theirs', title: 'Theirs', editable: false),
      ],
    );
    await t.tap(find.text('Theirs'));
    await t.pumpAndSettle();
    expect(find.byType(TaskDialog), findsNothing);
    await t.tap(find.text('Mine'));
    await t.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Mine'), findsOneWidget);
  });

  testWidgets('former coach name shown', (t) async {
    await openCoachTasks(
      t,
      open: () => [
        taskJson(id: 'mine', title: 'Mine', coach: meAuthor()),
        taskJson(id: 'old', title: 'Old', editable: false),
      ],
    );
    expect(find.text('From Ion Pop'), findsOneWidget);
    expect(find.textContaining('From Ana'), findsNothing);
  });

  testWidgets('client sees the name only for a coach other than theirs', (
    t,
  ) async {
    await openAsClient(
      t,
      '/tasks',
      open: () => [
        taskJson(id: 'a', title: 'Current'),
        taskJson(
          id: 'b',
          title: 'Former',
          editable: false,
          coach: authorJson(id: 'u9', firstName: 'Dan', lastName: 'Rus'),
        ),
      ],
      more: (api) => api.on(
        'GET',
        '/me/coach',
        (_) => FakeResponse.json(200, myCoachJson(coachId: 'u2')),
      ),
    );
    expect(find.text('From Dan Rus'), findsOneWidget);
    expect(find.text('From Ion Pop'), findsNothing);
  });

  testWidgets('paused coach sees the banner and no Add task', (t) async {
    await openCoachTasks(
      t,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
    );
    expect(
      find.text(
        'The relationship with this client is paused; tasks are read-only.',
      ),
      findsOneWidget,
    );
    expect(find.text('Add task'), findsNothing);
  });
}
