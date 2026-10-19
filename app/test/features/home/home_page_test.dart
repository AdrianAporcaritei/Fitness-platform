import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

Future<FakeApi> _pumpHome(
  WidgetTester t,
  Map<String, dynamic> user, {
  Map<String, dynamic>? profile,
}) async {
  final api = FakeApi();
  const own = '/clients/11111111-1111-1111-1111-111111111111';
  api.on('GET', own, (_) => FakeResponse.json(200, clientSummaryJson()));
  api.on('GET', '$own/health-notes', (_) => FakeResponse.json(200, <Object>[]));
  api.on('GET', '$own/goals', (_) => FakeResponse.json(200, <Object>[]));
  api.on(
    'GET',
    '$own/profile',
    (_) => profile == null
        ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
        : FakeResponse.json(200, profile),
  );
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(200, tokenJson(now: testNow, user: user)),
  );
  await pumpApp(t, api: api, store: store, initialLocation: '/home');
  return api;
}

void main() {
  testWidgets('active client: greeting, role, no banner', (t) async {
    await _pumpHome(t, userJson(role: 'CLIENT', status: 'ACTIVE'));
    expect(find.text('Hello, Ana'), findsOneWidget);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Resend'), findsNothing);
  });

  testWidgets('pending client: banner with the email', (t) async {
    await _pumpHome(t, userJson(role: 'CLIENT', status: 'PENDING'));
    expect(find.text('Client'), findsOneWidget);
    expect(
      find.text('Confirm your email – we sent a link to ana@example.ro'),
      findsOneWidget,
    );
  });

  testWidgets('resend sends the bearer token and shows Sent', (t) async {
    final api = await _pumpHome(t, userJson(status: 'PENDING'));
    api.on('POST', '/auth/verify-email/resend', (_) => FakeResponse.empty(204));
    await t.tap(find.widgetWithText(TextButton, 'Resend'));
    await t.pumpAndSettle();
    final req = api.requests.last;
    expect(req.path, endsWith('/auth/verify-email/resend'));
    expect(req.headers['Authorization'], 'Bearer access-1');
    final sent = find.widgetWithText(TextButton, 'Sent');
    expect(sent, findsOneWidget);
    expect(t.widget<TextButton>(sent).onPressed, isNull);
  });

  testWidgets('resend rate limited shows the wait text', (t) async {
    final api = await _pumpHome(t, userJson(status: 'PENDING'));
    api.on(
      'POST',
      '/auth/verify-email/resend',
      (_) => FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 600),
    );
    await t.tap(find.widgetWithText(TextButton, 'Resend'));
    await t.pumpAndSettle();
    expect(
      find.text('Too many attempts. Try again in 10 min.'),
      findsOneWidget,
    );
  });

  testWidgets('sign out goes to login and revokes the token', (t) async {
    final api = await _pumpHome(t, userJson(status: 'ACTIVE'));
    api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
    await t.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
    await t.pumpAndSettle();
    expect(currentLocation(t), startsWith('/login'));
    expect(api.count('POST', '/auth/logout'), 1);
  });

  testWidgets('client home shows Complete your profile until it exists', (
    t,
  ) async {
    await _pumpHome(t, userJson(role: 'CLIENT', status: 'ACTIVE'));
    expect(find.text('Complete your profile'), findsOneWidget);
    expect(find.text('My profile'), findsNothing);
    await t.tap(find.widgetWithText(FilledButton, 'Complete profile'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/profile');
  });

  testWidgets('client home shows My profile link once completed', (t) async {
    await _pumpHome(
      t,
      userJson(role: 'CLIENT', status: 'ACTIVE'),
      profile: clientProfileJson(),
    );
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Complete your profile'), findsNothing);
  });

  testWidgets('client home shows My profile when the profile fails to load', (
    t,
  ) async {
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
      '/clients/11111111-1111-1111-1111-111111111111/profile',
      (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
    );
    await pumpApp(t, api: api, store: store, initialLocation: '/home');
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Complete your profile'), findsNothing);
  });

  testWidgets('admin home shows neither', (t) async {
    final api = await _pumpHome(t, userJson(role: 'ADMIN', status: 'ACTIVE'));
    expect(find.text('Complete your profile'), findsNothing);
    expect(find.text('My profile'), findsNothing);
    expect(api.requests.where((r) => r.path.endsWith('/profile')), isEmpty);
  });
}
