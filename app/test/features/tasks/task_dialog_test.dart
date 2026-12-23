import 'package:ana_fit_lab/features/tasks/task_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'tasks_test_support.dart';

Finder _field(String label) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == label,
);

Finder get _save => find.widgetWithText(FilledButton, 'Save');

Future<void> _openNew(WidgetTester t) async {
  await t.tap(find.text('Add task'));
  await t.pumpAndSettle();
  expect(find.text('New task'), findsOneWidget);
}

void main() {
  testWidgets('title required and max 200', (t) async {
    Object? body;
    await openCoachTasks(
      t,
      more: (api) => api.on('POST', '/clients/c1/tasks', (r) {
        body = r.data;
        return FakeResponse.json(201, taskJson());
      }),
    );
    await _openNew(t);
    expect(t.widget<FilledButton>(_save).onPressed, isNull);
    await t.enterText(_field('Title'), '   ');
    await t.pump();
    expect(t.widget<FilledButton>(_save).onPressed, isNull);
    await t.enterText(_field('Title'), 'x' * 250);
    await t.pump();
    expect(find.text('200/200'), findsOneWidget);
    expect(
      t.widget<TextField>(_field('Description (optional)')).maxLength,
      2000,
    );
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(body, {'title': 'x' * 200, 'description': null, 'dueDate': null});
    expect(find.byType(TaskDialog), findsNothing);
  });

  testWidgets('due day picker starts at the client today', (t) async {
    Map<String, dynamic>? body;
    await openCoachTasks(
      t,
      more: (api) => api.on('POST', '/clients/c1/tasks', (r) {
        body = r.data as Map<String, dynamic>;
        return FakeResponse.json(201, taskJson());
      }),
    );
    await _openNew(t);
    await t.enterText(_field('Title'), 'Walk');
    await t.tap(_field('Due day (optional)'));
    await t.pumpAndSettle();
    final picker = t.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    // The overview's today, not the device's (2026-10-11).
    expect(picker.firstDate, DateTime(2026, 12, 9));
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(body!['dueDate'], startsWith('2026-12-09'));
  });

  testWidgets('server DUE_DATE_IN_PAST shown on the due field', (t) async {
    await openCoachTasks(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/tasks',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'dueDate', 'code': 'DUE_DATE_IN_PAST'},
          ],
        ),
      ),
    );
    await _openNew(t);
    await t.enterText(_field('Title'), 'Walk');
    await t.pump();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(
      t
          .widget<TextField>(
            find.descendant(
              of: find.byType(TaskDialog),
              matching: _field('Due day (optional)'),
            ),
          )
          .decoration!
          .errorText,
      "The due day can't be in the past.",
    );
  });

  testWidgets('edit saves an overdue task and can clear its day', (t) async {
    Map<String, dynamic>? body;
    await openCoachTasks(
      t,
      open: () => [
        taskJson(
          title: 'Old day',
          description: 'Notes',
          dueDate: '2026-12-01',
          coach: meAuthor(),
        ),
      ],
      more: (api) => api.on('PUT', '/clients/c1/tasks/t1', (r) {
        body = r.data as Map<String, dynamic>;
        return FakeResponse.json(200, taskJson());
      }),
    );
    await t.tap(find.text('Old day'));
    await t.pumpAndSettle();
    // The picker opens although the day is before its first date.
    await t.tap(_field('Due day (optional)'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel').last);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Clear date'));
    await t.pumpAndSettle();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(body, {'title': 'Old day', 'description': 'Notes', 'dueDate': null});
  });

  testWidgets('cancel task asks for confirmation and calls cancel', (t) async {
    var open = [taskJson(title: 'Drop me', coach: meAuthor())];
    final api = await openCoachTasks(
      t,
      open: () => open,
      more: (api) => api.on('POST', '/clients/c1/tasks/t1/cancel', (_) {
        open = [];
        return FakeResponse.json(200, taskJson(status: 'CANCELLED'));
      }),
    );
    await t.tap(find.text('Drop me'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel task'));
    await t.pumpAndSettle();
    expect(
      find.text('Cancel this task? The client will see it as cancelled.'),
      findsOneWidget,
    );
    await t.tap(find.text('Keep'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/clients/c1/tasks/t1/cancel'), 0);
    await t.tap(find.text('Cancel task'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Cancel task'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/clients/c1/tasks/t1/cancel'), 1);
    expect(find.byType(TaskDialog), findsNothing);
    expect(find.text('Drop me'), findsNothing);
  });

  testWidgets('a task closed meanwhile shows the error and reloads', (t) async {
    var open = [taskJson(title: 'Stale', coach: meAuthor())];
    await openCoachTasks(
      t,
      open: () => open,
      more: (api) => api.on('PUT', '/clients/c1/tasks/t1', (_) {
        open = [];
        return FakeResponse.problem(409, 'TASK_NOT_OPEN');
      }),
    );
    await t.tap(find.text('Stale'));
    await t.pumpAndSettle();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text('This task is no longer open.'), findsOneWidget);
    expect(find.text('No open tasks'), findsOneWidget);
  });
}
