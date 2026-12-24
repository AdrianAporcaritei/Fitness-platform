import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ana_fit_lab/features/client/home/client_home_page.dart';
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _reset = '/reset-password?token=tok';
const _strong = 'a-long-password';

Future<void> _fillReset(
  WidgetTester t, {
  String password = _strong,
  String confirm = _strong,
}) async {
  await t.enterText(find.byType(TextFormField).at(0), password);
  await t.enterText(find.byType(TextFormField).at(1), confirm);
  await t.tap(find.widgetWithText(FilledButton, 'Set new password'));
  await t.pumpAndSettle();
}

Future<void> _fillForgot(WidgetTester t, String email) async {
  await t.enterText(find.byType(TextFormField), email);
  await t.tap(find.widgetWithText(FilledButton, 'Send reset link'));
  await t.pumpAndSettle();
}

FakeApi _confirmApi(FakeResponse Function() r) {
  final api = FakeApi();
  api.on('POST', '/auth/password-reset/confirm', (_) => r());
  return api;
}

FakeResponse _session({String first = 'Ana', String refresh = 'refresh-new'}) =>
    FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        refresh: refresh,
        user: userJson(status: 'ACTIVE', firstName: first),
      ),
    );

void main() {
  group('forgot', () {
    testWidgets('invalid email shows an error and sends nothing', (t) async {
      final api = FakeApi();
      await pumpApp(t, api: api, initialLocation: '/forgot-password');
      await _fillForgot(t, 'nope');
      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('202 replaces the form with the sent text', (t) async {
      final api = FakeApi();
      api.on(
        'POST',
        '/auth/password-reset/request',
        (_) => FakeResponse.empty(202),
      );
      await pumpApp(t, api: api, initialLocation: '/forgot-password');
      await _fillForgot(t, '  ana@example.ro ');
      expect((api.requests.last.data as Map)['email'], 'ana@example.ro');
      expect(find.textContaining("we've sent a link"), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      await t.tap(find.text('Go to login'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/login');
    });

    testWidgets('429 shows the rate limit message and keeps the form', (
      t,
    ) async {
      final api = FakeApi();
      api.on(
        'POST',
        '/auth/password-reset/request',
        (_) => FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 60),
      );
      await pumpApp(t, api: api, initialLocation: '/forgot-password');
      await _fillForgot(t, 'ana@example.ro');
      expect(find.textContaining('Too many attempts'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Go to login'), findsOneWidget);
    });
  });

  group('reset', () {
    testWidgets('passwords do not trigger the iOS strong password panel', (
      t,
    ) async {
      await pumpApp(t, initialLocation: _reset);
      final fields = t.widgetList<EditableText>(find.byType(EditableText));
      expect(fields, hasLength(2));
      for (final field in fields) {
        expect(field.obscureText, isTrue);
        // newPassword would make iOS replace the keyboard with its own panel.
        expect(field.autofillHints, [AutofillHints.password]);
      }
    });

    testWidgets('mismatch shows an error and sends nothing', (t) async {
      final api = FakeApi();
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t, confirm: 'something-else-1');
      expect(find.text("Passwords don't match"), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('short password fails the policy client-side', (t) async {
      final api = FakeApi();
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t, password: 'short', confirm: 'short');
      expect(find.text('Use 10–64 characters'), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('INVALID_TOKEN shows the invalid view and links to forgot', (
      t,
    ) async {
      final api = _confirmApi(() => FakeResponse.problem(400, 'INVALID_TOKEN'));
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t);
      expect(
        find.text('This reset link is invalid or has expired'),
        findsOneWidget,
      );
      await t.tap(find.text('Request a new link'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/forgot-password');
    });

    testWidgets('ACCOUNT_SUSPENDED shows a banner', (t) async {
      final api = _confirmApi(
        () => FakeResponse.problem(403, 'ACCOUNT_SUSPENDED'),
      );
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t);
      expect(find.text('Your account is suspended.'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('server PASSWORD_POLICY shows under the field', (t) async {
      final api = _confirmApi(
        () => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'newPassword', 'code': 'PASSWORD_POLICY'},
          ],
        ),
      );
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t);
      expect(api.count('POST', '/auth/password-reset/confirm'), 1);
      expect(find.text('Use 10–64 characters'), findsOneWidget);
    });

    testWidgets('success signs in and goes home', (t) async {
      final api = _confirmApi(_session);
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t);
      final body =
          api.requests.lastWhere((r) => r.method == 'POST').data as Map;
      expect(body['token'], 'tok');
      expect(body['newPassword'], _strong);
      expect(currentLocation(t), '/home');
      expect(find.byType(ClientHomePage), findsOneWidget);
    });

    testWidgets(
      'success while another user is signed in replaces the session',
      (t) async {
        final store = MemoryTokenStore();
        await store.write('r1', testNow.add(const Duration(days: 10)));
        final api = _confirmApi(() => _session(first: 'Maria'));
        api.on(
          'POST',
          '/auth/refresh',
          (_) => FakeResponse.json(
            200,
            tokenJson(
              now: testNow,
              user: userJson(status: 'ACTIVE', firstName: 'Ana'),
            ),
          ),
        );
        await pumpApp(t, api: api, store: store, initialLocation: _reset);
        expect(currentLocation(t), _reset);
        await _fillReset(t);
        expect(currentLocation(t), '/home');
        expect(find.byType(ClientHomePage), findsOneWidget);
        final auth = appContainer(t).read(authControllerProvider);
        expect(auth, isA<SignedIn>());
        expect((auth as SignedIn).user.firstName, 'Maria');
        expect((await store.read())!.token, 'refresh-new');
      },
    );

    for (final loc in ['/reset-password', '/reset-password?token=']) {
      testWidgets('missing token ($loc) shows invalid with no request', (
        t,
      ) async {
        final api = FakeApi();
        await pumpApp(t, api: api, initialLocation: loc);
        expect(
          find.text('This reset link is invalid or has expired'),
          findsOneWidget,
        );
        expect(api.requests, isEmpty);
      });
    }
  });

  group('reset with two-factor', () {
    const appText = 'Enter the 6-digit code from your authenticator app.';
    final submitCode = find.widgetWithText(FilledButton, 'Continue');

    Future<FakeApi> openStep(
      WidgetTester t,
      FakeResponse Function() second,
    ) async {
      final api = FakeApi()
        ..on(
          'POST',
          '/auth/password-reset/confirm',
          (r) => (r.data as Map)['code'] == null
              ? FakeResponse.problem(403, 'TWO_FACTOR_REQUIRED')
              : second(),
        );
      await pumpApp(t, api: api, initialLocation: _reset);
      await _fillReset(t);
      expect(find.text(appText), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
      return api;
    }

    Future<void> sendCode(WidgetTester t, String code) async {
      await t.enterText(find.byType(TextFormField), code);
      await t.pump();
      await t.tap(submitCode);
      await t.pumpAndSettle();
    }

    void expectEmptyForm(WidgetTester t) {
      expect(find.text(appText), findsNothing);
      final fields = t.widgetList<EditableText>(find.byType(EditableText));
      expect(fields.map((f) => f.controller.text), ['', '']);
    }

    testWidgets('sends the token, password and code, then goes home', (
      t,
    ) async {
      final api = await openStep(t, _session);
      await sendCode(t, '012 345');
      final body =
          api.requests.lastWhere((r) => r.method == 'POST').data as Map;
      expect(body['token'], 'tok');
      expect(body['newPassword'], _strong);
      expect(body['code'], '012345');
      expect(currentLocation(t), '/home');
    });

    testWidgets('what is typed while the first request runs is not sent with '
        'the code', (t) async {
      final gate = Completer<FakeResponse>();
      final api = FakeApi()
        ..on(
          'POST',
          '/auth/password-reset/confirm',
          (r) => (r.data as Map)['code'] == null ? gate.future : _session(),
        );
      await pumpApp(t, api: api, initialLocation: _reset);
      await t.enterText(find.byType(TextFormField).at(0), _strong);
      await t.enterText(find.byType(TextFormField).at(1), _strong);
      await t.tap(find.widgetWithText(FilledButton, 'Set new password'));
      await t.pump();
      await t.enterText(find.byType(TextFormField).at(0), 'never-confirmed');
      gate.complete(FakeResponse.problem(403, 'TWO_FACTOR_REQUIRED'));
      await t.pumpAndSettle();
      await sendCode(t, '123456');
      final body =
          api.requests.lastWhere((r) => r.method == 'POST').data as Map;
      expect(body['code'], '123456');
      expect(body['newPassword'], _strong);
    });

    testWidgets('a wrong code keeps the step', (t) async {
      final api = await openStep(
        t,
        () => FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE'),
      );
      await sendCode(t, '123456');
      expect(
        find.text('The code is wrong or was already used.'),
        findsOneWidget,
      );
      expect(find.text(appText), findsOneWidget);
      expect(api.count('POST', '/auth/password-reset/confirm'), 2);
    });

    testWidgets('INVALID_TOKEN shows the invalid link view', (t) async {
      await openStep(t, () => FakeResponse.problem(400, 'INVALID_TOKEN'));
      await sendCode(t, '123456');
      expect(
        find.text('This reset link is invalid or has expired'),
        findsOneWidget,
      );
    });

    testWidgets('ACCOUNT_SUSPENDED goes back to the form', (t) async {
      await openStep(t, () => FakeResponse.problem(403, 'ACCOUNT_SUSPENDED'));
      await sendCode(t, '123456');
      expect(find.text('Your account is suspended.'), findsOneWidget);
      expectEmptyForm(t);
    });

    testWidgets('a refused password goes back to its field', (t) async {
      await openStep(
        t,
        () => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'newPassword', 'code': 'PASSWORD_POLICY'},
          ],
        ),
      );
      await sendCode(t, '123456');
      expect(find.text('Use 10–64 characters'), findsOneWidget);
      expectEmptyForm(t);
    });

    testWidgets('Back returns to an empty form', (t) async {
      await openStep(t, _session);
      await t.tap(find.text('Back'));
      await t.pumpAndSettle();
      expectEmptyForm(t);
      expect(currentLocation(t), _reset);
    });
  });
}
