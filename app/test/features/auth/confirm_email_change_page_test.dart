import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

const _loc = '/confirm-email-change?token=tok';
const _confirm = '/auth/confirm-email-change';
const _done = 'Your new email address is now active. Sign in with it.';
const _doneOther =
    'The new email address is now active. '
    'Use it the next time you sign in to that account.';
const _invalid = 'This confirmation link is invalid or has expired';

FakeApi _api(FakeResponse Function() answer) {
  final api = FakeApi();
  api.on('POST', _confirm, (_) => answer());
  return api;
}

/// Signs in from a stored token; once the link was confirmed, the next
/// refresh answers [afterwards].
Future<MemoryTokenStore> _pumpSignedIn(
  WidgetTester t,
  FakeApi api, {
  FakeResponse? afterwards,
  String locale = 'en',
}) async {
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on('POST', '/auth/refresh', (_) {
    if (api.count('POST', _confirm) > 0) return afterwards!;
    return FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(status: 'ACTIVE', locale: locale),
      ),
    );
  });
  await pumpApp(t, api: api, store: store, initialLocation: _loc);
  return store;
}

void main() {
  testWidgets('signed out: confirms and offers sign-in', (t) async {
    final api = _api(() => FakeResponse.empty(204));
    await pumpApp(t, api: api, initialLocation: _loc);
    expect(find.text('Email changed'), findsOneWidget);
    expect(find.text(_done), findsOneWidget);
    expect((api.requests.single.data as Map)['token'], 'tok');
    await t.tap(find.text('Go to login'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/login');
  });

  testWidgets(
    'signed in as this account: ends the session, keeps the message',
    (t) async {
      final api = _api(() => FakeResponse.empty(204));
      final store = await _pumpSignedIn(
        t,
        api,
        afterwards: FakeResponse.problem(401, 'INVALID_REFRESH_TOKEN'),
      );
      expect(appContainer(t).read(authControllerProvider), isA<SignedOut>());
      expect(await store.read(), isNull);
      expect(currentLocation(t), _loc);
      expect(find.text(_done), findsOneWidget);
      expect(find.text('Go to login'), findsOneWidget);
      expect(api.count('POST', _confirm), 1);
    },
  );

  testWidgets('signed in as another account: stays signed in', (t) async {
    final api = _api(() => FakeResponse.empty(204));
    final store = await _pumpSignedIn(
      t,
      api,
      afterwards: FakeResponse.json(
        200,
        tokenJson(
          now: testNow,
          refresh: 'refresh-2',
          user: userJson(status: 'ACTIVE'),
        ),
      ),
    );
    expect(api.count('POST', '/auth/refresh'), 2);
    expect(appContainer(t).read(authControllerProvider), isA<SignedIn>());
    expect((await store.read())!.token, 'refresh-2');
    expect(find.text(_doneOther), findsOneWidget);
    expect(find.text(_done), findsNothing);
    final sent = api.requests.singleWhere((r) => r.path.endsWith(_confirm));
    expect(sent.headers.containsKey('Authorization'), isFalse);
    await t.tap(find.text('Go home'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/home');
  });

  testWidgets('an unreachable server after confirming keeps the session', (
    t,
  ) async {
    final api = _api(() => FakeResponse.empty(204));
    await _pumpSignedIn(t, api, afterwards: FakeResponse.networkError());
    expect(appContainer(t).read(authControllerProvider), isA<SignedIn>());
    expect(find.text(_doneOther), findsOneWidget);
  });

  testWidgets('signed in as another account, in Romanian', (t) async {
    final api = _api(() => FakeResponse.empty(204));
    await _pumpSignedIn(
      t,
      api,
      locale: 'ro',
      afterwards: FakeResponse.json(
        200,
        tokenJson(
          now: testNow,
          user: userJson(status: 'ACTIVE', locale: 'ro'),
        ),
      ),
    );
    expect(
      find.text(
        'Noua adresă de email este activă. '
        'Folosește-o la următoarea autentificare în acel cont.',
      ),
      findsOneWidget,
    );
    expect(find.text('Mergi la pagina principală'), findsOneWidget);
  });

  testWidgets('invalid or missing token shows the link problem', (t) async {
    final api = _api(() => FakeResponse.problem(400, 'INVALID_TOKEN'));
    await pumpApp(t, api: api, initialLocation: _loc);
    expect(find.text(_invalid), findsOneWidget);
    expect(
      find.textContaining(
        'If you already confirmed the change, sign in with your new address.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
    await t.tap(find.text('Go to login'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/login');
  });

  for (final loc in ['/confirm-email-change', '/confirm-email-change?token=']) {
    testWidgets('a missing token ($loc) sends nothing', (t) async {
      final api = FakeApi();
      await pumpApp(t, api: api, initialLocation: loc);
      expect(find.text(_invalid), findsOneWidget);
      expect(api.requests, isEmpty);
    });
  }

  for (final (status, code, message) in [
    (409, 'EMAIL_TAKEN', 'An account with this email already exists.'),
    (403, 'ACCOUNT_SUSPENDED', 'Your account is suspended.'),
  ]) {
    testWidgets('$code is explained', (t) async {
      final api = _api(() => FakeResponse.problem(status, code));
      await pumpApp(t, api: api, initialLocation: _loc);
      expect(find.text("The email wasn't changed"), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Go to login'), findsOneWidget);
    });
  }

  testWidgets('a network failure can be retried', (t) async {
    var calls = 0;
    final api = _api(
      () =>
          ++calls == 1 ? FakeResponse.networkError() : FakeResponse.empty(204),
    );
    await pumpApp(t, api: api, initialLocation: _loc);
    expect(find.text(_done), findsNothing);
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text(_done), findsOneWidget);
    expect(api.count('POST', _confirm), 2);
  });

  testWidgets('sends the token once', (t) async {
    final api = _api(() => FakeResponse.empty(204));
    await _pumpSignedIn(
      t,
      api,
      afterwards: FakeResponse.problem(401, 'INVALID_REFRESH_TOKEN'),
    );
    await t.pumpAndSettle();
    expect(api.count('POST', _confirm), 1);
  });
}
