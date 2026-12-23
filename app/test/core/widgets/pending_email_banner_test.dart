import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// A pending client's home, which carries the banner.
Future<FakeApi> _pumpPending(WidgetTester t) async {
  final api = FakeApi();
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(200, tokenJson(now: testNow, user: userJson())),
  );
  await pumpApp(t, api: api, store: store, initialLocation: '/home');
  return api;
}

void main() {
  testWidgets('resend sends the bearer token and shows Sent', (t) async {
    final api = await _pumpPending(t);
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
    final api = await _pumpPending(t);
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
}
