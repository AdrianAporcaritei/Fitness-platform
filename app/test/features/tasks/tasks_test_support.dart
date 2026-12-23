import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../client_profile/client_test_support.dart';
import '../coach/coach_test_support.dart';

/// The signed-in fixture user's id (`userJson`).
const me = '11111111-1111-1111-1111-111111111111';

/// The signed-in coach as a task author.
Map<String, Object?> meAuthor() => authorJson(id: me, firstName: 'Ana');

/// Serves the open tasks and the history of [clientId]; the lists are read on
/// every request, so tests change them to move tasks around.
void tasksRoutes(
  FakeApi api,
  String clientId, {
  List<Map<String, Object?>> Function()? open,
  List<Map<String, Object?>> Function()? history,
}) {
  api.on(
    'GET',
    '/clients/$clientId/tasks',
    (_) => FakeResponse.json(200, open?.call() ?? <Object>[]),
  );
  api.on(
    'GET',
    '/clients/$clientId/tasks/history',
    (r) => FakeResponse.json(
      200,
      taskPageJson(
        history?.call() ?? [],
        page: int.parse('${r.queryParameters['page'] ?? 0}'),
      ),
    ),
  );
}

/// The client signed in at [location].
Future<FakeApi> openAsClient(
  WidgetTester t,
  String location, {
  List<Map<String, Object?>> Function()? open,
  List<Map<String, Object?>> Function()? history,
  void Function(FakeApi api)? more,
}) => pumpClientApp(
  t,
  location: location,
  size: const Size(800, 3000),
  setup: (api) {
    tasksRoutes(api, me, open: open, history: history);
    more?.call(api);
  },
);

/// The coach signed in on client `c1`'s tasks page.
Future<FakeApi> openCoachTasks(
  WidgetTester t, {
  List<Map<String, Object?>> Function()? open,
  List<Map<String, Object?>> Function()? history,
  Map<String, dynamic>? summary,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: '/coach/clients/c1/tasks',
  size: const Size(800, 2400),
  setup: (api) {
    clientRoutes(api, summary: summary);
    tasksRoutes(api, 'c1', open: open, history: history);
    more?.call(api);
  },
);
