import 'dart:async';
import 'dart:convert';

import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:ana_fit_lab/core/widgets/form_error_banner.dart';
import 'package:ana_fit_lab/features/client_profile/delete_account_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _id = '11111111-1111-1111-1111-111111111111';

late MemoryTokenStore _store;

/// The signed-in client's profile with the delete dialog open.
Future<FakeApi> _openDialog(WidgetTester t, {FakeHandler? delete}) async {
  final api = FakeApi();
  _store = MemoryTokenStore();
  await _store.write('r1', testNow.add(const Duration(days: 10)));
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
  for (final path in ['health-notes', 'goals']) {
    api.on(
      'GET',
      '/clients/$_id/$path',
      (_) => FakeResponse.json(200, <Object>[]),
    );
  }
  api.on(
    'GET',
    '/clients/$_id/measurements',
    (_) => FakeResponse.json(200, measurementListJson([])),
  );
  if (delete != null) api.on('DELETE', '/me', delete);
  await pumpApp(t, api: api, store: _store, initialLocation: '/profile');
  t.view.physicalSize = const Size(1280, 3000);
  await t.pumpAndSettle();
  await t.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
  await t.pumpAndSettle();
  return api;
}

final _confirm = find.widgetWithText(FilledButton, 'Delete permanently');
final _password = find.widgetWithText(TextFormField, 'Your password');

bool _enabled(WidgetTester t) =>
    t.widget<FilledButton>(_confirm).onPressed != null;

Future<void> _tick(WidgetTester t) async {
  await t.tap(find.byType(CheckboxListTile));
  await t.pump();
}

Future<void> _type(WidgetTester t, String text) async {
  await t.enterText(_password, text);
  await t.pump();
}

Future<void> _submit(WidgetTester t) async {
  await _type(t, ' secret 1 ');
  await _tick(t);
  await t.tap(_confirm);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('lists what gets deleted', (t) async {
    await _openDialog(t);
    for (final item in [
      'your profile and health notes',
      'measurements',
      'workouts and plans',
      'meal plans and food diary',
      'reviews from your coach',
      'your chat with your coach, which also disappears for them',
    ]) {
      expect(find.text('• $item'), findsOneWidget);
    }
  });

  testWidgets('needs both the checkbox and a password', (t) async {
    await _openDialog(t);
    expect(_enabled(t), isFalse);
    await _tick(t);
    expect(_enabled(t), isFalse);
    await _tick(t);
    await _type(t, 'secret');
    expect(_enabled(t), isFalse);
    await _tick(t);
    expect(_enabled(t), isTrue);
  });

  testWidgets('cancel closes without a request', (t) async {
    final api = await _openDialog(t);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.byType(DeleteAccountDialog), findsNothing);
    expect(api.count('DELETE', '/me'), 0);
  });

  testWidgets('back and escape cannot close it while deleting', (t) async {
    final gate = Completer<FakeResponse>();
    await _openDialog(t, delete: (_) => gate.future);
    await _type(t, 'secret');
    await _tick(t);
    await t.tap(_confirm);
    await t.pump();

    await t.binding.handlePopRoute();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    // Two frames: the first only starts an exit animation.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(DeleteAccountDialog), findsOneWidget);

    gate.complete(FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(DeleteAccountDialog), findsNothing);
  });

  testWidgets('a wrong password is shown under the field', (t) async {
    await _openDialog(
      t,
      delete: (_) => FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD'),
    );
    await _submit(t);

    expect(find.byType(DeleteAccountDialog), findsOneWidget);
    expect(
      find.descendant(
        of: _password,
        matching: find.text('The current password is incorrect.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);

    await _type(t, 'other');
    expect(find.text('The current password is incorrect.'), findsNothing);
  });

  testWidgets('too many attempts is a banner', (t) async {
    await _openDialog(
      t,
      delete: (_) =>
          FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 120),
    );
    await _submit(t);

    expect(
      find.widgetWithText(
        FormErrorBanner,
        'Too many attempts. Try again in 2 min.',
      ),
      findsOneWidget,
    );
    expect(_enabled(t), isTrue);
  });

  testWidgets('success deletes, then signs out without logout', (t) async {
    Object? sent;
    final gate = Completer<FakeResponse>();
    final api = await _openDialog(
      t,
      delete: (r) {
        sent = jsonDecode(jsonEncode(r.data));
        return gate.future;
      },
    );
    await _type(t, ' secret 1 ');
    await _tick(t);
    await t.tap(_confirm);
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      t
          .widget<FilledButton>(
            find.descendant(
              of: find.byType(DeleteAccountDialog),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );

    gate.complete(FakeResponse.empty(204));
    await t.pumpAndSettle();

    expect(sent, {'password': ' secret 1 '});
    // Nothing after the delete: no /auth/logout, no refetch.
    expect(api.requests.last.method, 'DELETE');
    expect(
      appContainer(t).read(authControllerProvider),
      const SignedOut(reason: SignedOutReason.accountDeleted),
    );
    expect(await _store.read(), isNull);
    expect(find.byType(DeleteAccountDialog), findsNothing);
    expect(currentLocation(t), startsWith('/login'));
    expect(
      find.text('Your account and all your data were deleted.'),
      findsOneWidget,
    );
  });
}
