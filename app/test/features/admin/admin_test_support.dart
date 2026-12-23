import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// Signs in as an admin (UI in [locale]) and opens [at]. [overview] answers
/// `GET /admin/overview` (default: [adminOverviewJson]). [setup] registers
/// more routes before the app starts.
Future<FakeApi> pumpAdmin(
  WidgetTester t, {
  String at = '/admin',
  String locale = 'en',
  FakeHandler? overview,
  Size? size,
  FakeChatSocket? chatSocket,
  void Function(FakeApi api)? setup,
}) async {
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
        user: userJson(role: 'ADMIN', status: 'ACTIVE', locale: locale),
      ),
    ),
  );
  api.on(
    'GET',
    '/admin/overview',
    overview ?? (_) => FakeResponse.json(200, adminOverviewJson()),
  );
  // Both lists are empty unless a test says otherwise.
  api.on(
    'GET',
    '/admin/users',
    (_) => FakeResponse.json(200, adminUserPageJson()),
  );
  setup?.call(api);
  await pumpApp(
    t,
    api: api,
    store: store,
    initialLocation: at,
    chatSocket: chatSocket,
  );
  if (size != null) {
    t.view.physicalSize = size;
    await t.pumpAndSettle();
  }
  return api;
}
