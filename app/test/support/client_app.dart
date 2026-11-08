import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_container.dart';
import 'fake_api.dart';
import 'fixtures.dart';
import 'test_app.dart';

/// Pumps the app signed in as a client at [location]; [setup] registers the
/// routes the page under test loads before the first frame.
Future<FakeApi> pumpClientApp(
  WidgetTester t, {
  required String location,
  required void Function(FakeApi api) setup,
  Size size = const Size(1280, 900),
  String locale = 'en',
}) async {
  final api = FakeApi();
  setup(api);
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: 'CLIENT', locale: locale),
      ),
    ),
  );
  await pumpApp(t, api: api, store: store, initialLocation: location);
  t.view.physicalSize = size;
  await t.pumpAndSettle();
  return api;
}
