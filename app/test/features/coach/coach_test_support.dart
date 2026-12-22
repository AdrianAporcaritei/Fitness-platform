import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// Signs in as a coach (UI in [locale]) and opens [location]. [clients] answers
/// `GET /coach/clients` and [exercises] `GET /coach/exercises` (default:
/// empty lists; `GET /coach/workouts` is empty, override it in [setup]). [setup] registers more routes before the app starts;
/// [chatSocket] receives live chat events pushed by the test.
Future<FakeApi> pumpCoach(
  WidgetTester t, {
  String location = '/coach/clients',
  String status = 'ACTIVE',
  String locale = 'en',
  FakeHandler? clients,
  FakeHandler? exercises,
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
        user: userJson(role: 'COACH', status: status, locale: locale),
      ),
    ),
  );
  api.on(
    'GET',
    '/coach/clients',
    clients ?? (_) => FakeResponse.json(200, clientPageJson()),
  );
  api.on(
    'GET',
    '/coach/exercises',
    exercises ?? (_) => FakeResponse.json(200, exercisePageJson()),
  );
  api.on(
    'GET',
    '/coach/workouts',
    (_) => FakeResponse.json(200, workoutPageJson()),
  );
  setup?.call(api);
  await pumpApp(
    t,
    api: api,
    store: store,
    initialLocation: location,
    chatSocket: chatSocket,
  );
  if (size != null) {
    t.view.physicalSize = size;
    await t.pumpAndSettle();
  }
  return api;
}

/// Query parameters of the last `GET /coach/clients`.
Map<String, dynamic> lastListQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/coach/clients'))
    .queryParameters;

/// Query parameters of the last `GET /coach/exercises`.
Map<String, dynamic> lastExerciseQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/coach/exercises'))
    .queryParameters;
