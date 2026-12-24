import 'dart:async';

import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _login = '/auth/login';
const _appText = 'Enter the 6-digit code from your authenticator app.';
const _wrongCode = 'The code is wrong or was already used.';

final _continue = find.widgetWithText(FilledButton, 'Continue');

FakeResponse _session(RequestOptions _) => FakeResponse.json(
  200,
  tokenJson(
    now: testNow,
    user: userJson(role: 'ADMIN', status: 'ACTIVE'),
  ),
);

/// Answers TWO_FACTOR_REQUIRED without a code and [second] with one.
FakeApi _api([FakeHandler second = _session]) => FakeApi()
  ..on('GET', '/admin/overview', (_) {
    return FakeResponse.json(200, adminOverviewJson());
  })
  ..on('GET', '/admin/users', (_) {
    return FakeResponse.json(200, adminUserPageJson());
  })
  ..on(
    'POST',
    _login,
    (r) => (r.data as Map)['code'] == null
        ? FakeResponse.problem(403, 'TWO_FACTOR_REQUIRED')
        : second(r),
  );

Future<void> _signIn(WidgetTester t) async {
  await t.enterText(find.byType(TextFormField).at(0), 'ana@example.ro');
  await t.enterText(find.byType(TextFormField).at(1), 'secret-password');
  await t.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await t.pumpAndSettle();
}

Future<FakeApi> _openStep(
  WidgetTester t, {
  FakeHandler second = _session,
  String at = '/login',
}) async {
  final api = _api(second);
  await pumpApp(t, api: api, initialLocation: at);
  await _signIn(t);
  expect(find.text(_appText), findsOneWidget);
  return api;
}

Future<void> _sendCode(WidgetTester t, String code) async {
  await t.enterText(find.byType(TextFormField), code);
  await t.pump();
  await t.tap(_continue);
  await t.pumpAndSettle();
}

Map<dynamic, dynamic> _lastBody(FakeApi api) =>
    api.requests.lastWhere((r) => r.uri.path.endsWith(_login)).data as Map;

EditableText _field(WidgetTester t) =>
    t.widget<EditableText>(find.byType(EditableText));

String _text(WidgetTester t, int index) => t
    .widgetList<EditableText>(find.byType(EditableText))
    .elementAt(index)
    .controller
    .text;

void main() {
  testWidgets('a sign-in without two-factor never shows the code step', (
    t,
  ) async {
    final api = _api()..on('POST', _login, _session);
    await pumpApp(t, api: api, initialLocation: '/login');
    await _signIn(t);
    expect(find.text(_appText), findsNothing);
    expect(currentLocation(t), '/admin');
    expect(api.count('POST', _login), 1);
  });

  testWidgets('another 403 does not open the code step', (t) async {
    final api = FakeApi()
      ..on(
        'POST',
        _login,
        (_) => FakeResponse.problem(403, 'ACCOUNT_SUSPENDED'),
      );
    await pumpApp(t, api: api, initialLocation: '/login');
    await _signIn(t);
    expect(find.text(_appText), findsNothing);
    expect(find.text('Your account is suspended.'), findsOneWidget);
  });

  testWidgets('TWO_FACTOR_REQUIRED replaces the form and is no error', (
    t,
  ) async {
    await _openStep(t);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('Forgot password?'), findsNothing);
    expect(
      find.text('Enter the code from your authenticator app.'),
      findsNothing,
    );
    expect(find.byIcon(Icons.error_outline), findsNothing);
    expect(currentLocation(t), '/login');
  });

  testWidgets('sends email, password and code, and lands on /admin', (t) async {
    final api = await _openStep(t);
    await _sendCode(t, '123456');
    final body = _lastBody(api);
    expect(body['email'], 'ana@example.ro');
    expect(body['password'], 'secret-password');
    expect(body['code'], '123456');
    expect(currentLocation(t), '/admin');
  });

  testWidgets('what is typed while the first request runs is not sent with the '
      'code', (t) async {
    final gate = Completer<FakeResponse>();
    final api = _api()
      ..on(
        'POST',
        _login,
        (r) => (r.data as Map)['code'] == null ? gate.future : _session(r),
      );
    await pumpApp(t, api: api, initialLocation: '/login');
    await t.enterText(find.byType(TextFormField).at(0), ' ana@example.ro ');
    await t.enterText(find.byType(TextFormField).at(1), 'secret-password');
    await t.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await t.pump();
    await t.enterText(find.byType(TextFormField).at(0), 'other@example.ro');
    await t.enterText(find.byType(TextFormField).at(1), 'edited');
    gate.complete(FakeResponse.problem(403, 'TWO_FACTOR_REQUIRED'));
    await t.pumpAndSettle();
    await _sendCode(t, '123456');
    final body = _lastBody(api);
    expect(body['email'], 'ana@example.ro');
    expect(body['password'], 'secret-password');
    expect(currentLocation(t), '/admin');
  });

  testWidgets('lands on from', (t) async {
    await _openStep(t, at: '/login?from=%2Fadmin%2Fcoaches');
    await _sendCode(t, '123456');
    expect(currentLocation(t), '/admin/coaches');
  });

  testWidgets('a code pasted with spaces keeps its leading zero', (t) async {
    final api = await _openStep(t);
    await _sendCode(t, ' 012\u00a0345 ');
    expect(_lastBody(api)['code'], '012345');
  });

  testWidgets('an app code needs exactly 6 digits', (t) async {
    final api = await _openStep(t);
    for (final typed in ['', '12345', '1234567', '12345a']) {
      await t.enterText(find.byType(TextFormField), typed);
      await t.pump();
      expect(
        t.widget<FilledButton>(_continue).onPressed,
        isNull,
        reason: typed,
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
    }
    expect(api.count('POST', _login), 1);
  });

  testWidgets('Enter sends the code', (t) async {
    final api = await _openStep(t);
    await t.enterText(find.byType(TextFormField), '123456');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(_lastBody(api)['code'], '123456');
    expect(currentLocation(t), '/admin');
  });

  testWidgets('the keyboard follows the kind of code', (t) async {
    await _openStep(t);
    expect(_field(t).keyboardType, TextInputType.number);
    expect(_field(t).autofillHints, [AutofillHints.oneTimeCode]);
    expect(_field(t).obscureText, isFalse);
    await t.tap(find.text('Use a backup code'));
    await t.pumpAndSettle();
    expect(_field(t).keyboardType, TextInputType.text);
    expect(_field(t).autofillHints, isNull);
    // Autocorrect would change what was typed.
    expect(_field(t).autocorrect, isFalse);
    expect(_field(t).enableSuggestions, isFalse);
  });

  testWidgets('a backup code is sent as typed, trimmed', (t) async {
    final api = await _openStep(t);
    await t.tap(find.text('Use a backup code'));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(_continue).onPressed, isNull);
    await _sendCode(t, ' abcde fgh-1O ');
    expect(_lastBody(api)['code'], 'abcde fgh-1O');
    expect(currentLocation(t), '/admin');
  });

  testWidgets('switching the kind of code clears the field and the error', (
    t,
  ) async {
    await _openStep(
      t,
      second: (_) => FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE'),
    );
    await _sendCode(t, '123456');
    expect(find.text(_wrongCode), findsOneWidget);
    await t.tap(find.text('Use a backup code'));
    await t.pumpAndSettle();
    expect(find.text(_wrongCode), findsNothing);
    expect(_text(t, 0), '');
    await _sendCode(t, 'ABCDE-12345');
    expect(find.text(_wrongCode), findsOneWidget);
    await t.tap(find.text('Use the authenticator app'));
    await t.pumpAndSettle();
    expect(find.text(_wrongCode), findsNothing);
    expect(_text(t, 0), '');
    expect(find.text(_appText), findsOneWidget);
  });

  testWidgets('a wrong code keeps the step, and a new one can be sent', (
    t,
  ) async {
    await _openStep(
      t,
      second: (r) => (r.data as Map)['code'] == '111111'
          ? FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE')
          : _session(r),
    );
    await _sendCode(t, '111111');
    expect(find.text(_wrongCode), findsOneWidget);
    expect(find.text(_appText), findsOneWidget);
    await _sendCode(t, '222222');
    expect(currentLocation(t), '/admin');
  });

  testWidgets('the code field is not focused at first, but again after an '
      'error', (t) async {
    await _openStep(
      t,
      second: (_) => FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE'),
    );
    expect(_field(t).focusNode.hasFocus, isFalse);
    await _sendCode(t, '123456');
    expect(_field(t).focusNode.hasFocus, isTrue);
    await t.tap(find.text('Use a backup code'));
    await t.pumpAndSettle();
    expect(_field(t).focusNode.hasFocus, isFalse);
    await t.enterText(find.byType(TextFormField), 'ABCDE-12345');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.text(_wrongCode), findsOneWidget);
    expect(_field(t).focusNode.hasFocus, isTrue);
  });

  testWidgets('screen readers announce the instruction and the error', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await _openStep(
      t,
      second: (_) => FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE'),
    );
    expect(
      t.getSemantics(find.text(_appText)),
      isSemantics(label: _appText, isLiveRegion: true),
    );
    await _sendCode(t, '123456');
    expect(
      t.getSemantics(find.text(_wrongCode)),
      isSemantics(label: _wrongCode, isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('RATE_LIMITED keeps the step and shows the wait', (t) async {
    await _openStep(
      t,
      second: (_) =>
          FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 900),
    );
    await _sendCode(t, '123456');
    expect(
      find.text('Too many attempts. Try again in 15 min.'),
      findsOneWidget,
    );
    expect(find.text(_appText), findsOneWidget);
  });

  testWidgets('a network failure keeps the step and the typed code', (t) async {
    var calls = 0;
    await _openStep(
      t,
      second: (r) => ++calls == 1 ? FakeResponse.networkError() : _session(r),
    );
    await _sendCode(t, '123 456');
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text(_appText), findsOneWidget);
    expect(_text(t, 0), '123 456');
    await t.tap(_continue);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin');
  });

  for (final (status, code, message) in [
    (401, 'INVALID_CREDENTIALS', 'Email or password is incorrect.'),
    (403, 'ACCOUNT_SUSPENDED', 'Your account is suspended.'),
  ]) {
    testWidgets('$code goes back to the form with its message', (t) async {
      await _openStep(t, second: (_) => FakeResponse.problem(status, code));
      await _sendCode(t, '123456');
      expect(find.text(_appText), findsNothing);
      expect(find.text(message), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(_text(t, 0), 'ana@example.ro');
      expect(_text(t, 1), '');
      // The form works again, and the step opens empty.
      await _signIn(t);
      expect(find.text(_appText), findsOneWidget);
      expect(_text(t, 0), '');
    });
  }

  testWidgets('Back keeps the email and empties the password', (t) async {
    final api = await _openStep(t);
    await t.tap(find.text('Back'));
    await t.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(_text(t, 0), 'ana@example.ro');
    expect(_text(t, 1), '');
    expect(find.text('Required'), findsNothing);
    expect(api.count('POST', _login), 1);
  });

  testWidgets('a double tap sends once; all is disabled while sending', (
    t,
  ) async {
    final gate = Completer<FakeResponse>();
    final api = await _openStep(t, second: (_) => gate.future);
    await t.enterText(find.byType(TextFormField), '123456');
    await t.pump();
    await t.tap(_continue);
    await t.tap(_continue);
    await t.pump(const Duration(milliseconds: 50));
    expect(api.count('POST', _login), 2); // the password step and one code
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    for (final button in t.widgetList<TextButton>(
      find.descendant(
        of: find.byType(AutofillGroup),
        matching: find.byType(TextButton),
      ),
    )) {
      expect(button.onPressed, isNull);
    }
    expect(t.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    gate.complete(FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE'));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(t.widget<FilledButton>(_continue).onPressed, isNotNull);
  });

  for (final (reason, notice) in [
    (SignedOutReason.suspended, 'Your account is suspended.'),
    (SignedOutReason.sessionEnded, 'Your session ended. Please sign in again.'),
  ]) {
    testWidgets('the ${reason.name} notice is not above the code step', (
      t,
    ) async {
      await pumpApp(t, api: _api(), initialLocation: '/login');
      await appContainer(t)
          .read(authControllerProvider.notifier)
          .logout(reason: reason);
      await t.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);
      await _signIn(t);
      expect(find.text(_appText), findsOneWidget);
      expect(find.text(notice), findsNothing);
    });
  }

  for (final locale in ['en', 'ro']) {
    testWidgets('fits 360 px ($locale)', (t) async {
      await pumpApp(
        t,
        api: _api(
          (_) =>
              FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 900),
        ),
        initialLocation: '/login',
        browserLocale: Locale(locale),
      );
      t.view.physicalSize = const Size(360, 640);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField).at(0), 'ana@example.ro');
      await t.enterText(find.byType(TextFormField).at(1), 'secret-password');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField), '123456');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(t.takeException(), isNull);
      final toBackup = find.text(
        locale == 'en' ? 'Use a backup code' : 'Folosește un cod de rezervă',
      );
      await t.ensureVisible(toBackup);
      await t.tap(toBackup);
      await t.pumpAndSettle();
      expect(
        find.text(locale == 'en' ? 'Backup code' : 'Cod de rezervă'),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });
  }
}
