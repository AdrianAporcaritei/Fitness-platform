import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:ana_fit_lab/features/legal/legal_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// Opens [location] as a returning user who still has to accept the texts.
Future<FakeApi> _pumpOldUser(
  WidgetTester t,
  String location, {
  String role = 'COACH',
}) async {
  final api = FakeApi();
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: role, status: 'ACTIVE', consentRequired: true),
      ),
    ),
  );
  api.on(
    'GET',
    '/coach/dashboard',
    (_) => FakeResponse.json(200, coachDashboardJson()),
  );
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  await pumpApp(t, api: api, store: store, initialLocation: location);
  return api;
}

Future<void> _continue(WidgetTester t) async {
  final button = find.widgetWithText(FilledButton, 'Continue');
  await t.ensureVisible(button);
  await t.tap(button);
  await t.pumpAndSettle();
}

void main() {
  test('both languages have the same structure', () {
    for (final document in LegalDocument.values) {
      final en = legalSections(document, 'en');
      final ro = legalSections(document, 'ro');
      expect(ro.map((s) => s.lines.length), en.map((s) => s.lines.length));
    }
  });

  testWidgets('both pages open without an account and switch language', (
    t,
  ) async {
    await pumpApp(t, initialLocation: '/privacy');
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('What we store'), findsOneWidget);
    await t.tap(find.text('RO'));
    await t.pumpAndSettle();
    expect(find.text('Ce date păstrăm'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/login');
  });

  testWidgets('an old account must accept, then reaches its page', (t) async {
    final api = await _pumpOldUser(t, '/coach/dashboard');
    api.on(
      'POST',
      '/me/consents',
      (_) => FakeResponse.json(200, userJson(role: 'COACH', status: 'ACTIVE')),
    );
    expect(currentLocation(t), startsWith('/consent'));
    expect(api.count('GET', '/coach/dashboard'), 0);

    await _continue(t);
    expect(api.count('POST', '/me/consents'), 0);
    expect(find.textContaining('Tick the box to continue'), findsOneWidget);

    await tickConsents(t);
    await _continue(t);
    final body =
        api.requests.firstWhere((r) => r.path.endsWith('/me/consents')).data
            as Map;
    expect(body['version'], legalVersion);
    expect(body['terms'], true);
    expect(currentLocation(t), '/coach/dashboard');
  });

  testWidgets('a client is asked for both and may delete the account instead', (
    t,
  ) async {
    await _pumpOldUser(t, '/', role: 'CLIENT');
    expect(currentLocation(t), '/consent');
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    await t.ensureVisible(find.text('Delete account'));
    await t.tap(find.text('Delete account'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('the texts stay readable before accepting', (t) async {
    await _pumpOldUser(t, '/terms');
    expect(currentLocation(t), '/terms');
  });

  testWidgets('outdated texts show a message', (t) async {
    final api = await _pumpOldUser(t, '/');
    api.on(
      'POST',
      '/me/consents',
      (_) => FakeResponse.problem(409, 'CONSENT_OUTDATED'),
    );
    await tickConsents(t);
    await _continue(t);
    expect(find.textContaining('The terms have changed'), findsOneWidget);
    expect(currentLocation(t), '/consent');
  });
}
