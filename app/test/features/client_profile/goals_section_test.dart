import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_test_support.dart';

Future<void> _pick(WidgetTester t, String label, String option) async {
  await t.tap(find.text(label).last);
  await t.pumpAndSettle();
  await t.tap(find.text(option).last);
  await t.pumpAndSettle();
}

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save'));
  await t.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

FakeHandler _goals(List<Map<String, dynamic>> goals) =>
    (_) => FakeResponse.json(200, goals);

void main() {
  testWidgets('empty list says so and offers Add goal', (t) async {
    await openClient(t);
    expect(find.text('No goals yet.'), findsOneWidget);
    expect(find.text('Add goal'), findsOneWidget);
  });

  testWidgets('values render with unit', (t) async {
    await openClient(
      t,
      goals: _goals([
        goalJson(startValue: 80, targetValue: 72.5, targetDate: '2026-12-31'),
      ]),
    );
    expect(find.text('Weight loss'), findsOneWidget);
    expect(find.text('80 kg → 72.5 kg'), findsOneWidget);
    expect(find.text('Target date: Dec 31, 2026'), findsOneWidget);
    expect(find.text('Ana Pop · Coach'), findsOneWidget);
  });

  testWidgets('custom goal shows its description', (t) async {
    await openClient(
      t,
      goals: _goals([
        goalJson(
          type: 'CUSTOM',
          description: 'Run a 10k',
          startValue: null,
          targetValue: null,
          unit: null,
        ),
      ]),
    );
    expect(find.text('Custom'), findsOneWidget);
    expect(find.text('Run a 10k'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
  });

  testWidgets('closed goals show their status and no actions', (t) async {
    await openClient(
      t,
      goals: _goals([
        goalJson(
          status: 'ACHIEVED',
          setBy: null,
          canEdit: false,
          canChangeStatus: false,
        ),
      ]),
    );
    expect(find.text('Achieved'), findsOneWidget);
    expect(find.text('Former user'), findsOneWidget);
    expect(find.text('Mark achieved'), findsNothing);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('close asks for confirmation and sends PATCH ACHIEVED', (
    t,
  ) async {
    Map<String, dynamic>? sent;
    var status = 'ACTIVE';
    await openClient(
      t,
      goals: (_) => FakeResponse.json(200, [
        goalJson(
          status: status,
          canEdit: status == 'ACTIVE',
          canChangeStatus: status == 'ACTIVE',
        ),
      ]),
      more: (api) => api.on('PATCH', '/clients/c1/goals/g1', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        status = 'ACHIEVED';
        return FakeResponse.json(200, goalJson(status: status));
      }),
    );
    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    expect(find.text('Mark this goal as achieved?'), findsOneWidget);
    expect(sent, isNull);
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pumpAndSettle();

    expect(sent, {'status': 'ACHIEVED'});
    expect(find.text('Achieved'), findsOneWidget);
    expect(find.text('Mark achieved'), findsNothing);
  });

  testWidgets('abandon sends PATCH ABANDONED', (t) async {
    Map<String, dynamic>? sent;
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) => api.on('PATCH', '/clients/c1/goals/g1', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        return FakeResponse.json(200, goalJson(status: 'ABANDONED'));
      }),
    );
    await t.tap(find.text('Abandon'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Abandon'));
    await t.pumpAndSettle();
    expect(sent, {'status': 'ABANDONED'});
  });

  testWidgets('cancel in the confirmation sends nothing', (t) async {
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) => api.on(
        'PATCH',
        '/clients/c1/goals/g1',
        (_) => throw TestFailure('must not be sent'),
      ),
    );
    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Mark this goal as achieved?'), findsNothing);
  });

  testWidgets('close button is disabled while saving', (t) async {
    final pending = Completer<FakeResponse>();
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) =>
          api.on('PATCH', '/clients/c1/goals/g1', (_) => pending.future),
    );
    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pump();
    await t.pump();

    TextButton button(String label) =>
        t.widget<TextButton>(find.widgetWithText(TextButton, label));
    expect(button('Mark achieved').onPressed, isNull);
    expect(button('Abandon').onPressed, isNull);

    pending.complete(FakeResponse.json(200, goalJson(status: 'ACHIEVED')));
    await t.pumpAndSettle();
  });

  testWidgets('GOAL_CLOSED reloads the section and shows the message', (
    t,
  ) async {
    var closed = false;
    await openClient(
      t,
      goals: (_) => FakeResponse.json(200, [
        goalJson(
          status: closed ? 'ABANDONED' : 'ACTIVE',
          canEdit: !closed,
          canChangeStatus: !closed,
        ),
      ]),
      more: (api) => api.on('PATCH', '/clients/c1/goals/g1', (_) {
        closed = true;
        return FakeResponse.problem(409, 'GOAL_CLOSED');
      }),
    );
    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pumpAndSettle();

    expect(
      find.text("This goal is already closed and can't be changed."),
      findsOneWidget,
    );
    expect(find.text('Abandoned'), findsOneWidget);
    expect(find.text('Mark achieved'), findsNothing);
  });

  testWidgets('a status change finishing after leaving the page is ignored', (
    t,
  ) async {
    final pending = Completer<FakeResponse>();
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) =>
          api.on('PATCH', '/clients/c1/goals/g1', (_) => pending.future),
    );
    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pump();
    await t.tap(find.byIcon(Icons.arrow_back));
    await t.pumpAndSettle();
    expect(find.text('Goals'), findsNothing);

    pending.complete(FakeResponse.json(200, goalJson(status: 'ACHIEVED')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('closing the edit form after GOAL_CLOSED reloads the list', (
    t,
  ) async {
    var closed = false;
    var loads = 0;
    await openClient(
      t,
      goals: (_) {
        loads++;
        return FakeResponse.json(200, [
          goalJson(
            status: closed ? 'ACHIEVED' : 'ACTIVE',
            canEdit: !closed,
            canChangeStatus: !closed,
          ),
        ]);
      },
      more: (api) => api.on('PUT', '/clients/c1/goals/g1', (_) {
        closed = true;
        return FakeResponse.problem(409, 'GOAL_CLOSED');
      }),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await t.enterText(_field('Target value'), '70');
    await _save(t);
    expect(
      find.text("This goal is already closed and can't be changed."),
      findsOneWidget,
    );
    final before = loads;
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();

    expect(loads, before + 1);
    expect(find.text('Achieved'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('edit form prefills values in the user locale', (t) async {
    await openClient(
      t,
      locale: 'ro',
      goals: _goals([goalJson(startValue: 80.5, targetValue: 72)]),
    );
    await t.tap(find.text('Editează'));
    await t.pumpAndSettle();
    expect(
      t.widget<TextFormField>(_field('Valoare de start')).controller!.text,
      '80,5',
    );
    expect(
      t.widget<TextFormField>(_field('Valoare țintă')).controller!.text,
      '72',
    );
  });

  testWidgets('add sends POST with the values and unit', (t) async {
    final goals = <Map<String, dynamic>>[];
    Map<String, dynamic>? sent;
    await openClient(
      t,
      goals: (_) => FakeResponse.json(200, goals),
      more: (api) => api.on('POST', '/clients/c1/goals', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        goals.add(goalJson());
        return FakeResponse.json(201, goals.first);
      }),
    );
    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await _pick(t, 'Type', 'Weight loss');
    await t.enterText(_field('Start value'), '80,5');
    await t.enterText(_field('Target value'), '72');
    await _pick(t, 'Unit', 'kg');
    await _save(t);

    expect(sent!['type'], 'WEIGHT_LOSS');
    expect(sent!['startValue'], 80.5);
    expect(sent!['targetValue'], 72);
    expect(sent!['unit'], 'KG');
    expect(find.text('Save'), findsNothing);
    expect(find.text('80 kg → 72 kg'), findsOneWidget);
  });

  testWidgets('edit sends PUT with the full body', (t) async {
    Map<String, dynamic>? sent;
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) => api.on('PUT', '/clients/c1/goals/g1', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        return FakeResponse.json(200, goalJson());
      }),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await t.enterText(_field('Target value'), '70');
    await _save(t);
    expect(sent!['type'], 'WEIGHT_LOSS');
    expect(sent!['startValue'], 80);
    expect(sent!['targetValue'], 70);
    expect(sent!['unit'], 'KG');
  });

  testWidgets('form requires description for custom', (t) async {
    await openClient(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/goals',
        (_) => throw TestFailure('must not be sent'),
      ),
    );
    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await _pick(t, 'Type', 'Custom');
    await _save(t);
    expect(find.text('Add a description.'), findsOneWidget);
  });

  testWidgets('form requires all of start, target, unit or none', (t) async {
    await openClient(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/goals',
        (_) => throw TestFailure('must not be sent'),
      ),
    );
    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await _pick(t, 'Type', 'Maintenance');
    await t.enterText(_field('Target value'), '72');
    await _save(t);
    expect(
      find.text('Enter the target value together with its unit.'),
      findsWidgets,
    );
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a value of zero is out of range', (t) async {
    await openClient(t);
    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await _pick(t, 'Type', 'Maintenance');
    await t.enterText(_field('Start value'), '0');
    await t.enterText(_field('Target value'), '72');
    await _pick(t, 'Unit', 'kg');
    await _save(t);
    expect(
      find.text('This value is out of the allowed range.'),
      findsOneWidget,
    );
  });

  testWidgets('server field error shows and clears on edit', (t) async {
    await openClient(
      t,
      goals: _goals([goalJson()]),
      more: (api) => api.on(
        'PUT',
        '/clients/c1/goals/g1',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'targetValue', 'code': 'OUT_OF_RANGE'},
          ],
        ),
      ),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await _save(t);
    expect(
      find.text('This value is out of the allowed range.'),
      findsOneWidget,
    );
    await t.enterText(_field('Target value'), '71');
    await t.pumpAndSettle();
    expect(find.text('This value is out of the allowed range.'), findsNothing);
  });

  testWidgets('form fits a phone', (t) async {
    await openClient(t, size: const Size(390, 844));
    await t.scrollUntilVisible(find.text('Add goal'), 300);
    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    expect(find.text('Target date'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
