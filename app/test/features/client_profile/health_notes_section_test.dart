import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_test_support.dart';

Future<void> _pickType(WidgetTester t, String option) async {
  await t.tap(find.text('Type').last);
  await t.pumpAndSettle();
  await t.tap(find.text(option).last);
  await t.pumpAndSettle();
}

Future<void> _save(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Save'));
  await t.pumpAndSettle();
}

FakeHandler _notes(List<Map<String, dynamic>> notes) =>
    (_) => FakeResponse.json(200, notes);

void main() {
  testWidgets('empty list says so and offers Add note', (t) async {
    await openClient(t);
    expect(find.text('No health notes yet.'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
  });

  testWidgets('list shows author and role', (t) async {
    await openClient(
      t,
      healthNotes: _notes([
        healthNoteJson(),
        healthNoteJson(
          id: 'n2',
          description: 'Asthma',
          createdBy: authorJson(
            firstName: 'Radu',
            lastName: 'Ion',
            role: 'CLIENT',
          ),
        ),
      ]),
    );
    expect(find.text('Left knee pain'), findsOneWidget);
    expect(find.text('Ana Pop · Coach'), findsOneWidget);
    expect(find.text('Radu Ion · Client'), findsOneWidget);
    expect(find.text('Injury'), findsNWidgets(2));
    expect(find.text('Since Mar 1, 2026'), findsNWidgets(2));
  });

  testWidgets('deleted author shows "Former user"', (t) async {
    await openClient(t, healthNotes: _notes([healthNoteJson(createdBy: null)]));
    expect(find.text('Former user'), findsOneWidget);
  });

  testWidgets('inactive notes are muted and listed last', (t) async {
    await openClient(
      t,
      healthNotes: _notes([
        healthNoteJson(id: 'n1', description: 'Active one'),
        healthNoteJson(id: 'n2', description: 'Old one', active: false),
      ]),
    );
    expect(find.text('Inactive'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Active one')).dy,
      lessThan(t.getTopLeft(find.text('Old one')).dy),
    );
    final style = t.widget<Text>(find.text('Old one')).style;
    expect(
      style?.color,
      isNot(t.widget<Text>(find.text('Active one')).style?.color),
    );
  });

  testWidgets('buttons follow canEdit / canChangeStatus / canWrite', (t) async {
    await openClient(
      t,
      healthNotes: _notes([
        healthNoteJson(id: 'n1', description: 'Mine'),
        healthNoteJson(
          id: 'n2',
          description: 'Theirs',
          canEdit: false,
          canChangeStatus: true,
        ),
        healthNoteJson(
          id: 'n3',
          description: 'Locked',
          canEdit: false,
          canChangeStatus: false,
        ),
      ]),
    );
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Mark inactive'), findsNWidgets(2));
    expect(find.text('Add note'), findsOneWidget);
  });

  testWidgets('a read-only client has no Add note', (t) async {
    await openClient(
      t,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
      healthNotes: _notes([
        healthNoteJson(canEdit: false, canChangeStatus: false),
      ]),
    );
    expect(find.text('Left knee pain'), findsOneWidget);
    expect(find.text('Add note'), findsNothing);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('add sends POST and reloads', (t) async {
    final notes = <Map<String, dynamic>>[];
    Map<String, dynamic>? sent;
    await openClient(
      t,
      healthNotes: (_) => FakeResponse.json(200, notes),
      more: (api) => api.on('POST', '/clients/c1/health-notes', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        notes.add(healthNoteJson(description: 'Tight hamstring'));
        return FakeResponse.json(201, notes.first);
      }),
    );
    await t.tap(find.text('Add note'));
    await t.pumpAndSettle();
    await _pickType(t, 'Injury');
    await t.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Tight hamstring',
    );
    await _save(t);

    expect(sent!['type'], 'INJURY');
    expect(sent!['description'], 'Tight hamstring');
    expect(find.text('Save'), findsNothing);
    expect(find.text('Tight hamstring'), findsOneWidget);
  });

  testWidgets('empty description is rejected before sending', (t) async {
    await openClient(
      t,
      more: (api) => api.on(
        'POST',
        '/clients/c1/health-notes',
        (_) => throw TestFailure('must not be sent'),
      ),
    );
    await t.tap(find.text('Add note'));
    await t.pumpAndSettle();
    await _pickType(t, 'Other');
    await t.enterText(find.widgetWithText(TextFormField, 'Description'), '  ');
    await _save(t);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('edit sends PUT with cleared since date', (t) async {
    Map<String, dynamic>? sent;
    await openClient(
      t,
      healthNotes: _notes([healthNoteJson()]),
      more: (api) => api.on('PUT', '/clients/c1/health-notes/n1', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        return FakeResponse.json(200, healthNoteJson(sinceDate: null));
      }),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(find.text('Mar 1, 2026'), findsOneWidget);
    await t.tap(find.byTooltip('Clear date'));
    await t.pumpAndSettle();
    await _save(t);

    expect(sent!['type'], 'INJURY');
    expect(sent!['description'], 'Left knee pain');
    expect(sent!['sinceDate'], isNull);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('server field error shows under the field and clears on edit', (
    t,
  ) async {
    await openClient(
      t,
      healthNotes: _notes([healthNoteJson()]),
      more: (api) => api.on(
        'PUT',
        '/clients/c1/health-notes/n1',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'description', 'code': 'TOO_LONG'},
          ],
        ),
      ),
    );
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await _save(t);
    expect(find.text('Too long'), findsOneWidget);
    await t.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Shorter',
    );
    await t.pumpAndSettle();
    expect(find.text('Too long'), findsNothing);
  });

  testWidgets('a server field error without a field shows a banner', (t) async {
    await openClient(
      t,
      healthNotes: _notes([healthNoteJson()]),
      more: (api) => api.on(
        'PUT',
        '/clients/c1/health-notes/n1',
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'somethingElse', 'code': 'OUT_OF_RANGE'},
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
  });

  testWidgets('mark inactive sends PATCH active false', (t) async {
    Map<String, dynamic>? sent;
    var active = true;
    await openClient(
      t,
      healthNotes: (_) =>
          FakeResponse.json(200, [healthNoteJson(active: active)]),
      more: (api) => api.on('PATCH', '/clients/c1/health-notes/n1', (r) {
        sent = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
        active = false;
        return FakeResponse.json(200, healthNoteJson(active: false));
      }),
    );
    await t.tap(find.text('Mark inactive'));
    await t.pumpAndSettle();
    expect(sent, {'active': false});
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Mark active'), findsOneWidget);
  });

  testWidgets('a failing status change shows the message and reloads', (
    t,
  ) async {
    var loads = 0;
    await openClient(
      t,
      healthNotes: (_) {
        loads++;
        return FakeResponse.json(200, [healthNoteJson()]);
      },
      more: (api) => api.on(
        'PATCH',
        '/clients/c1/health-notes/n1',
        (_) => FakeResponse.problem(404, 'HEALTH_NOTE_NOT_FOUND'),
      ),
    );
    await t.tap(find.text('Mark inactive'));
    await t.pumpAndSettle();
    expect(find.text('This health note no longer exists.'), findsOneWidget);
    expect(loads, 2);
  });

  testWidgets('form fits a phone', (t) async {
    await openClient(t, size: const Size(390, 844));
    await t.scrollUntilVisible(find.text('Add note'), 300);
    await t.ensureVisible(find.text('Add note'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add note'));
    await t.pumpAndSettle();
    expect(find.text('Add health note'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
