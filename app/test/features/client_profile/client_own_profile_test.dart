import 'dart:convert';

import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _id = '11111111-1111-1111-1111-111111111111';

Future<FakeApi> _openOwn(
  WidgetTester t, {
  required List<Map<String, dynamic>> goals,
  void Function(FakeApi api)? more,
}) async {
  final api = FakeApi();
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: 'CLIENT', status: 'ACTIVE'),
      ),
    ),
  );
  api.on(
    'GET',
    '/clients/$_id',
    (_) => FakeResponse.json(200, clientSummaryJson(id: _id)),
  );
  api.on(
    'GET',
    '/clients/$_id/profile',
    (_) => FakeResponse.json(200, clientProfileJson()),
  );
  api.on(
    'GET',
    '/clients/$_id/health-notes',
    (_) => FakeResponse.json(200, <Object>[]),
  );
  api.on('GET', '/clients/$_id/goals', (_) => FakeResponse.json(200, goals));
  more?.call(api);
  await pumpApp(t, api: api, store: store, initialLocation: '/profile');
  return api;
}

void main() {
  testWidgets('client form hides the BMR formula field', (t) async {
    await _openOwn(t, goals: []);
    expect(currentLocation(t), '/profile');
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(of: dialog, matching: find.text('Dietary preference')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('BMR formula')),
      findsNothing,
    );
  });

  testWidgets('the back button returns home', (t) async {
    await _openOwn(t, goals: []);
    await t.tap(find.text('Home'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/home');
  });

  testWidgets('client can add a goal and close a goal set by the coach', (
    t,
  ) async {
    final goals = <Map<String, dynamic>>[
      goalJson(
        id: 'g1',
        setBy: authorJson(role: 'COACH'),
        canEdit: false,
        canChangeStatus: true,
      ),
    ];
    Map<String, dynamic>? created;
    Map<String, dynamic>? closed;
    await _openOwn(
      t,
      goals: goals,
      more: (api) {
        api.on(
          'GET',
          '/clients/$_id/goals',
          (_) => FakeResponse.json(200, goals),
        );
        api.on('POST', '/clients/$_id/goals', (r) {
          created = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
          goals.add(goalJson(id: 'g2', type: 'CUSTOM', description: 'Run 5k'));
          return FakeResponse.json(201, goals.last);
        });
        api.on('PATCH', '/clients/$_id/goals/g1', (r) {
          closed = jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>;
          goals[0] = goalJson(
            id: 'g1',
            status: 'ACHIEVED',
            canEdit: false,
            canChangeStatus: false,
          );
          return FakeResponse.json(200, goals[0]);
        });
      },
    );

    await t.tap(find.text('Mark achieved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Mark achieved'));
    await t.pumpAndSettle();
    expect(closed, {'status': 'ACHIEVED'});

    await t.tap(find.text('Add goal'));
    await t.pumpAndSettle();
    await t.tap(find.text('Type').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Custom').last);
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Run 5k',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(created!['type'], 'CUSTOM');
    expect(created!['description'], 'Run 5k');
  });
}
