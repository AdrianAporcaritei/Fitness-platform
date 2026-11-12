import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../client_profile/client_test_support.dart';
import '../coach/coach_test_support.dart';

/// Signs in as a coach and opens client `c1`'s progress page. [items]
/// answers every `GET /clients/c1/measurements` unless [list] is given.
Future<FakeApi> openProgress(
  WidgetTester t, {
  List<Map<String, dynamic>> items = const [],
  FakeHandler? list,
  Map<String, dynamic>? summary,
  String locale = 'en',
  Size? size,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: '/coach/clients/c1/progress',
  locale: locale,
  size: size,
  setup: (api) {
    clientRoutes(api, summary: summary);
    api.on(
      'GET',
      '/clients/c1/measurements',
      list ?? (_) => FakeResponse.json(200, measurementListJson(items)),
    );
    more?.call(api);
  },
);

/// Query parameters of every `GET /clients/c1/measurements`, in order.
List<Map<String, dynamic>> listQueries(FakeApi api) => [
  for (final r in api.requests)
    if (r.method == 'GET' && r.path.endsWith('/clients/c1/measurements'))
      r.queryParameters,
];
