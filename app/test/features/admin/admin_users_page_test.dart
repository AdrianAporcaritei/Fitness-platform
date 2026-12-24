import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

final _coaches = [
  adminUserJson(id: 'u1', clientCount: 7),
  adminUserJson(
    id: 'u2',
    firstName: 'Dan',
    lastName: 'Rusu',
    email: 'dan@example.ro',
    status: 'PENDING',
    createdAt: '2026-10-05T09:00:00Z',
    emailVerifiedAt: null,
    lastActiveAt: null,
    clientCount: 0,
  ),
];

Map<String, dynamic> _client(
  String id,
  String firstName, {
  Map<String, dynamic>? coach,
}) => adminUserJson(
  id: id,
  firstName: firstName,
  lastName: 'Client',
  email: '$id@example.ro',
  role: 'CLIENT',
  clientCount: null,
  currentCoach: coach,
);

/// Answers `GET /admin/users` with [items] on every requested page.
void Function(FakeApi) _list(List<Map<String, dynamic>> items, {int? total}) =>
    (api) => api.on(
      'GET',
      '/admin/users',
      (r) => FakeResponse.json(
        200,
        adminUserPageJson(
          items: items,
          page: r.queryParameters['page'] as int,
          totalItems: total,
        ),
      ),
    );

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.path.endsWith('/admin/users'))
    .queryParameters;

void main() {
  testWidgets('coach rows show name, email, status, signup date, last active '
      'and client count', (t) async {
    final api = await pumpAdmin(
      t,
      at: '/admin/coaches',
      setup: _list(_coaches),
    );
    expect('${_lastQuery(api)['role']}', 'COACH');
    for (final text in [
      'Maria Pavel',
      'maria@example.ro',
      'Active',
      'Oct 1, 2026',
      'Oct 10, 2026',
      '7',
      'Dan Rusu',
      'dan@example.ro',
      'Email not confirmed',
      'Oct 5, 2026',
      '0',
      '1–2 of 2',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('SIGNED UP'), findsOneWidget);
    expect(find.text('LAST ACTIVE'), findsOneWidget);
    expect(find.text('CURRENT COACH'), findsNothing);
  });

  testWidgets('client rows show the current coach, with Paused when paused, '
      'and "No coach" without one', (t) async {
    final api = await pumpAdmin(
      t,
      at: '/admin/clients',
      setup: _list([
        _client('c1', 'Ana', coach: adminCurrentCoachJson()),
        _client(
          'c2',
          'Bogdan',
          coach: adminCurrentCoachJson(
            firstName: 'Elena',
            lastName: 'Stan',
            relationshipStatus: 'PAUSED',
          ),
        ),
        _client('c3', 'Carmen'),
      ]),
    );
    expect('${_lastQuery(api)['role']}', 'CLIENT');
    expect(find.text('Ion Marin'), findsOneWidget);
    expect(find.text('Elena Stan'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('No coach'), findsOneWidget);
    expect(find.text('CURRENT COACH'), findsOneWidget);
  });

  testWidgets('missing last active shows a dash', (t) async {
    await pumpAdmin(t, at: '/admin/coaches', setup: _list([_coaches[1]]));
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('search is debounced and kept in the URL; status filter too', (
    t,
  ) async {
    final api = await pumpAdmin(
      t,
      at: '/admin/coaches?page=2',
      setup: _list(_coaches, total: 30),
    );
    final before = api.count('GET', '/admin/users');
    await t.enterText(find.byType(TextField), 'ma');
    await t.pump(const Duration(milliseconds: 100));
    await t.enterText(find.byType(TextField), 'mar');
    await t.pump(const Duration(milliseconds: 200));
    expect(api.count('GET', '/admin/users'), before);

    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches?q=mar');
    expect(_lastQuery(api), containsPair('q', 'mar'));
    expect(_lastQuery(api), containsPair('page', 0));
    expect(api.count('GET', '/admin/users'), before + 1);

    await t.tap(find.text('All statuses'));
    await t.pumpAndSettle();
    await t.tap(find.text('Suspended').last);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches?q=mar&status=suspended');
    expect('${_lastQuery(api)['status']}', 'SUSPENDED');
  });

  testWidgets('next and previous page; a page past the end goes to the last', (
    t,
  ) async {
    final api = await pumpAdmin(
      t,
      at: '/admin/clients',
      setup: _list([_client('c1', 'Ana')], total: 41),
    );
    final previous = find.widgetWithIcon(IconButton, Icons.chevron_left);
    final next = find.widgetWithIcon(IconButton, Icons.chevron_right);
    expect(find.text('1–1 of 41'), findsOneWidget);
    expect(t.widget<IconButton>(previous).onPressed, isNull);

    await t.tap(next);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients?page=2');
    expect(_lastQuery(api)['page'], 1);
    expect(find.text('21–21 of 41'), findsOneWidget);

    await t.tap(previous);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients');

    api.on(
      'GET',
      '/admin/users',
      (r) => FakeResponse.json(
        200,
        adminUserPageJson(
          items: r.queryParameters['page'] == 1 ? [_client('c1', 'Ana')] : [],
          page: r.queryParameters['page'] as int,
          totalItems: 21,
        ),
      ),
    );
    appContainer(t).read(routerProvider).go('/admin/clients?page=5');
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients?page=2');
    expect(find.text('Ana Client'), findsOneWidget);
  });

  testWidgets('empty, no matches, and error with Retry', (t) async {
    var fail = false;
    final api = await pumpAdmin(
      t,
      at: '/admin/coaches',
      setup: (api) => api.on(
        'GET',
        '/admin/users',
        (_) => fail
            ? FakeResponse.networkError()
            : FakeResponse.json(200, adminUserPageJson()),
      ),
    );
    expect(find.text('No coaches yet'), findsOneWidget);

    final router = appContainer(t).read(routerProvider);
    router.go('/admin/clients');
    await t.pumpAndSettle();
    expect(find.text('No clients yet'), findsOneWidget);

    router.go('/admin/clients?q=zzz');
    await t.pumpAndSettle();
    expect(find.text('No clients match these filters'), findsOneWidget);
    await t.tap(find.widgetWithText(OutlinedButton, 'Clear filters'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients');
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '');

    router.go('/admin/coaches?q=zzz');
    await t.pumpAndSettle();
    expect(find.text('No coaches match these filters'), findsOneWidget);

    fail = true;
    router.go('/admin/coaches?q=a');
    await t.pumpAndSettle();
    expect(find.text("Couldn't load the accounts."), findsOneWidget);
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );

    fail = false;
    final before = api.count('GET', '/admin/users');
    await t.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    await t.pumpAndSettle();
    expect(api.count('GET', '/admin/users'), before + 1);
    expect(find.text('No coaches match these filters'), findsOneWidget);
  });

  testWidgets('a row opens /admin/users/<id>', (t) async {
    await pumpAdmin(
      t,
      at: '/admin/coaches',
      setup: (api) {
        _list(_coaches)(api);
        api.on(
          'GET',
          '/admin/users/u2',
          (_) => FakeResponse.json(200, _coaches[1]),
        );
      },
    );
    await t.tap(find.text('Dan Rusu'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/users/u2');
  });

  testWidgets('a table when there is room for it', (t) async {
    await pumpAdmin(
      t,
      at: '/admin/coaches',
      size: const Size(1200, 900),
      setup: _list([adminUserJson(status: 'PENDING')]),
    );
    expect(find.text('SIGNED UP'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('cards when a table would cut the status off', (t) async {
    await pumpAdmin(
      t,
      at: '/admin/clients',
      size: const Size(1100, 900),
      setup: _list([
        _client('c1', 'Ana', coach: adminCurrentCoachJson()),
        _client('c2', 'Bogdan'),
      ]),
    );
    expect(find.text('SIGNED UP'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('360 px wide with a 60-character name and email: no overflow', (
    t,
  ) async {
    final name = 'N' * 60;
    final email = '${'e' * 49}@example.ro';
    expect(email, hasLength(60));
    await pumpAdmin(
      t,
      at: '/admin/clients',
      size: const Size(360, 800),
      setup: _list([
        adminUserJson(
          firstName: name,
          email: email,
          role: 'CLIENT',
          status: 'PENDING',
          clientCount: null,
          currentCoach: adminCurrentCoachJson(
            firstName: name,
            relationshipStatus: 'PAUSED',
          ),
        ),
      ]),
    );
    expect(find.text(email), findsOneWidget);
    expect(find.text('SIGNED UP'), findsNothing); // cards, not a table
    expect(t.takeException(), isNull);
  });
}
