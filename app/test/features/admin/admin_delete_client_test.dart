import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

const _path = '/admin/users/u1';

Future<FakeApi> _open(
  WidgetTester t, {
  String role = 'CLIENT',
  String status = 'ACTIVE',
  FakeHandler? delete,
  Size? size,
}) => pumpAdmin(
  t,
  at: _path,
  size: size,
  setup: (api) {
    api.on(
      'GET',
      _path,
      (_) => FakeResponse.json(
        200,
        adminUserJson(
          role: role,
          status: status,
          clientCount: role == 'COACH' ? 0 : null,
        ),
      ),
    );
    if (delete != null) api.on('DELETE', _path, delete);
  },
);

final _delete = find.widgetWithText(OutlinedButton, 'Delete account');
final _confirm = find.widgetWithText(FilledButton, 'Delete permanently');

Future<void> _fill(WidgetTester t, {String password = 'my-password'}) async {
  await t.ensureVisible(_delete);
  await t.pumpAndSettle();
  await t.tap(_delete);
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextFormField), password);
  await t.tap(find.byType(CheckboxListTile));
  await t.pump();
}

void main() {
  testWidgets('offered for a suspended client', (t) async {
    await _open(t, status: 'SUSPENDED');
    expect(_delete, findsOneWidget);
  });

  testWidgets('not offered for a coach', (t) async {
    await _open(t, role: 'COACH');
    expect(find.text('Suspend'), findsOneWidget);
    expect(_delete, findsNothing);
  });

  testWidgets('names the client and needs the password and the checkbox; '
      'Cancel sends nothing', (t) async {
    final api = await _open(t);
    await t.tap(_delete);
    await t.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(
      find.descendant(
        of: dialog,
        matching: find.text('Delete the account of Maria Pavel?'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('maria@example.ro')),
      findsOneWidget,
    );
    bool enabled() => t.widget<FilledButton>(_confirm).onPressed != null;
    expect(enabled(), isFalse);
    await t.enterText(find.byType(TextFormField), 'my-password');
    await t.pump();
    expect(enabled(), isFalse);
    await t.tap(find.byType(CheckboxListTile));
    await t.pump();
    expect(enabled(), isTrue);

    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(api.count('DELETE', _path), 0);
  });

  testWidgets('deletes, then shows a fresh client list', (t) async {
    Object? sent;
    final api = await _open(
      t,
      delete: (r) {
        sent = r.data;
        return FakeResponse.empty(204);
      },
    );
    await _fill(t);
    await t.tap(_confirm);
    await t.pumpAndSettle();

    expect(jsonDecode(jsonEncode(sent)), {'password': 'my-password'});
    expect(currentLocation(t), '/admin/clients');
    expect(find.text('Account deleted'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(api.count('GET', '/admin/users'), 1);
    expect(api.count('GET', _path), 1);
  });

  testWidgets('a wrong password stays in the dialog', (t) async {
    await _open(
      t,
      delete: (_) => FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD'),
    );
    await _fill(t);
    await t.tap(_confirm);
    await t.pumpAndSettle();
    expect(find.text('The current password is incorrect.'), findsOneWidget);
    expect(currentLocation(t), _path);
    expect(t.widget<FilledButton>(_confirm).onPressed, isNotNull);
  });

  testWidgets('an account that is already gone counts as deleted', (t) async {
    await _open(t, delete: (_) => FakeResponse.problem(404, 'USER_NOT_FOUND'));
    await _fill(t);
    await t.tap(_confirm);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients');
    expect(find.text('Account deleted'), findsOneWidget);
  });

  testWidgets('a double tap deletes once', (t) async {
    final gate = Completer<FakeResponse>();
    final api = await _open(t, delete: (_) => gate.future);
    await _fill(t);
    await t.tap(_confirm);
    await t.tap(_confirm);
    await t.pump();
    gate.complete(FakeResponse.empty(204));
    await t.pumpAndSettle();
    expect(api.count('DELETE', _path), 1);
  });

  testWidgets('fits a phone', (t) async {
    await _open(t, size: const Size(360, 700));
    await _fill(t);
    expect(t.takeException(), isNull);
  });
}
