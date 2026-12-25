import 'package:ana_fit_lab/core/widgets/form_error_banner.dart';
import 'package:ana_fit_lab/features/account/account_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../coach/coach_test_support.dart';

const _waiting = 'Waiting for confirmation at new@x.test';

Map<String, dynamic> _user({String? pendingEmail, String locale = 'en'}) =>
    userJson(
      role: 'COACH',
      status: 'ACTIVE',
      locale: locale,
      pendingEmail: pendingEmail,
    );

/// The coach's profile, signed in with [pendingEmail] waiting.
Future<FakeApi> _open(
  WidgetTester t, {
  String? pendingEmail,
  Size? size,
  String locale = 'en',
}) => pumpCoach(
  t,
  location: '/coach/profile',
  size: size,
  locale: locale,
  setup: (api) => api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: _user(pendingEmail: pendingEmail, locale: locale),
      ),
    ),
  ),
);

/// `GET /me` answers with [pendingEmail] waiting.
void _reloads(FakeApi api, {String? pendingEmail}) => api.on(
  'GET',
  '/me',
  (_) => FakeResponse.json(200, _user(pendingEmail: pendingEmail)),
);

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(AccountCard), matching: f);

Finder _inDialog(Finder f) =>
    find.descendant(of: find.byType(Dialog), matching: f);

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Finder _errorAt(String field, String message) =>
    find.descendant(of: _field(field), matching: find.text(message));

Future<void> _openDialog(WidgetTester t, String button) async {
  await t.tap(find.widgetWithText(OutlinedButton, button));
  await t.pumpAndSettle();
}

Future<void> _enter(
  WidgetTester t, {
  String email = 'new@x.test',
  String password = 'old-password-1',
}) async {
  await t.enterText(_field('New email'), email);
  await t.enterText(_field('Current password'), password);
}

Future<void> _save(WidgetTester t) async {
  await t.tap(_inDialog(find.byType(FilledButton)));
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String label) async {
  await t.tap(_inCard(find.widgetWithText(TextButton, label)));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('asks for the new email and the password', (t) async {
    final api = await _open(t);
    api.on('POST', '/me/email-change', (_) => FakeResponse.empty(204));
    _reloads(api, pendingEmail: 'new@x.test');
    expect(_inCard(find.textContaining('Waiting')), findsNothing);
    await _openDialog(t, 'Change email');

    await _save(t);
    expect(find.text('Required'), findsNWidgets(2));
    await _enter(t, email: 'not-an-email');
    await _save(t);
    expect(api.count('POST', '/me/email-change'), 0);

    await _enter(t, email: '  new@x.test ');
    await _save(t);
    final sent = api.requests.singleWhere(
      (r) => r.path.endsWith('/me/email-change'),
    );
    expect(sent.data, {
      'newEmail': 'new@x.test',
      'currentPassword': 'old-password-1',
    });
    expect(find.byType(Dialog), findsNothing);
    expect(_inCard(find.text(_waiting)), findsOneWidget);
    expect(_inCard(find.text('ana@example.ro')), findsOneWidget);
    expect(
      find.text('We sent a confirmation link to the new address.'),
      findsOneWidget,
    );
  });

  testWidgets('shows errors in place', (t) async {
    final api = await _open(t);
    var answer = FakeResponse.problem(409, 'EMAIL_TAKEN');
    api.on('POST', '/me/email-change', (_) => answer);
    await _openDialog(t, 'Change email');
    await _enter(t);
    await _save(t);
    expect(
      _errorAt('New email', 'An account with this email already exists.'),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);

    answer = FakeResponse.problem(400, 'EMAIL_UNCHANGED');
    await _save(t);
    expect(
      _errorAt('New email', 'This is already your email address.'),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);

    answer = FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD');
    await _save(t);
    expect(
      _errorAt('Current password', 'The current password is incorrect.'),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);

    answer = FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 600);
    await _save(t);
    expect(_inDialog(find.byType(FormErrorBanner)), findsOneWidget);
    expect(find.textContaining('Too many attempts'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('resends and cancels', (t) async {
    final api = await _open(t, pendingEmail: 'new@x.test');
    api.on('POST', '/me/email-change/resend', (_) => FakeResponse.empty(204));
    api.on('DELETE', '/me/email-change', (_) => FakeResponse.empty(204));
    _reloads(api);
    expect(_inCard(find.text(_waiting)), findsOneWidget);

    await _tapText(t, 'Resend');
    expect(api.count('POST', '/me/email-change/resend'), 1);
    expect(
      find.text('We sent a confirmation link to the new address.'),
      findsOneWidget,
    );
    expect(_inCard(find.text(_waiting)), findsOneWidget);

    await _tapText(t, 'Cancel');
    expect(api.count('DELETE', '/me/email-change'), 1);
    expect(_inCard(find.text(_waiting)), findsNothing);
    expect(_inCard(find.widgetWithText(TextButton, 'Resend')), findsNothing);
  });

  testWidgets('a cancelled change disappears even if a reload would fail', (
    t,
  ) async {
    final api = await _open(t, pendingEmail: 'new@x.test');
    api.on('DELETE', '/me/email-change', (_) => FakeResponse.empty(204));
    api.on('GET', '/me', (_) => FakeResponse.networkError());
    await _tapText(t, 'Cancel');
    expect(api.count('DELETE', '/me/email-change'), 1);
    expect(_inCard(find.text(_waiting)), findsNothing);
    expect(_inCard(find.text('ana@example.ro')), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed resend or cancel keeps the change', (t) async {
    final api = await _open(t, pendingEmail: 'new@x.test');
    api.on(
      'POST',
      '/me/email-change/resend',
      (_) => FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 600),
    );
    api.on('DELETE', '/me/email-change', (_) => FakeResponse.networkError());
    await _tapText(t, 'Resend');
    expect(find.textContaining('Too many attempts'), findsOneWidget);
    await _tapText(t, 'Cancel');
    expect(find.textContaining('Too many attempts'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(_inCard(find.text(_waiting)), findsOneWidget);
  });

  testWidgets('a change that is no longer pending disappears', (t) async {
    final api = await _open(t, pendingEmail: 'new@x.test');
    api.on(
      'POST',
      '/me/email-change/resend',
      (_) => FakeResponse.problem(409, 'NO_PENDING_EMAIL_CHANGE'),
    );
    _reloads(api);
    await _tapText(t, 'Resend');
    expect(
      find.text('There is no email change waiting for confirmation.'),
      findsOneWidget,
    );
    expect(_inCard(find.text(_waiting)), findsNothing);
  });

  testWidgets('changing the password clears the pending line', (t) async {
    final api = await _open(t, pendingEmail: 'new@x.test');
    api.on('POST', '/me/password', (_) => FakeResponse.empty(204));
    _reloads(api);
    await _openDialog(t, 'Change password');
    await t.enterText(_field('Current password'), 'old-password-1');
    await t.enterText(_field('New password'), 'new-password-1');
    await t.enterText(_field('Confirm password'), 'new-password-1');
    await _save(t);
    expect(api.count('GET', '/me'), 1);
    expect(_inCard(find.text(_waiting)), findsNothing);
  });

  for (final size in [const Size(390, 844), const Size(320, 640)]) {
    for (final locale in ['en', 'ro']) {
      testWidgets('fits ${size.width.toInt()} px wide ($locale)', (t) async {
        await _open(
          t,
          size: size,
          locale: locale,
          pendingEmail: 'a.rather.long.new.address@example-domain.test',
        );
        expect(t.takeException(), isNull);
        final button = _inCard(find.byType(OutlinedButton)).at(3);
        await t.ensureVisible(button);
        await t.pumpAndSettle();
        await t.tap(button);
        await t.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
