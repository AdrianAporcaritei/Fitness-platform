import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../coach/coach_test_support.dart';

/// Registers the read endpoints of client `c1` (no weekly reviews). [profile]
/// null = not completed (404 CLIENT_PROFILE_NOT_FOUND); [profileHandler] and
/// [summaryHandler] override the plain values.
void clientRoutes(
  FakeApi api, {
  Map<String, dynamic>? summary,
  FakeHandler? summaryHandler,
  Map<String, dynamic>? profile,
  FakeHandler? profileHandler,
  FakeHandler? healthNotes,
  FakeHandler? goals,
  List<Map<String, dynamic>> measurements = const [],
  FakeHandler? measurementsHandler,
  List<Map<String, dynamic>> targets = const [],
}) {
  api.on(
    'GET',
    '/clients/c1/overview',
    (_) => FakeResponse.json(200, clientOverviewJson(workouts: [])),
  );
  api.on(
    'GET',
    '/clients/c1/nutrition-targets',
    (_) => FakeResponse.json(200, targets),
  );
  api.on(
    'GET',
    '/clients/c1/meal-plans',
    (_) => FakeResponse.json(200, <Object>[]),
  );
  api.on(
    'GET',
    '/clients/c1/weekly-reviews',
    (_) => FakeResponse.json(200, weeklyReviewPageJson()),
  );
  api.on('GET', '/clients/c1/tasks', (_) => FakeResponse.json(200, <Object>[]));
  api.on(
    'GET',
    '/clients/c1/tasks/history',
    (_) => FakeResponse.json(200, taskPageJson([])),
  );
  api.on(
    'GET',
    '/clients/c1/measurements',
    measurementsHandler ??
        (_) => FakeResponse.json(200, measurementListJson(measurements)),
  );
  api.on(
    'GET',
    '/clients/c1',
    summaryHandler ??
        (_) => FakeResponse.json(200, summary ?? clientSummaryJson()),
  );
  api.on(
    'GET',
    '/clients/c1/profile',
    profileHandler ??
        (_) => profile == null
            ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
            : FakeResponse.json(200, profile),
  );
  api.on(
    'GET',
    '/clients/c1/health-notes',
    healthNotes ?? (_) => FakeResponse.json(200, <Object>[]),
  );
  api.on(
    'GET',
    '/clients/c1/goals',
    goals ?? (_) => FakeResponse.json(200, <Object>[]),
  );
}

Future<FakeApi> openClient(
  WidgetTester t, {
  Map<String, dynamic>? summary,
  FakeHandler? summaryHandler,
  Map<String, dynamic>? profile,
  FakeHandler? profileHandler,
  FakeHandler? healthNotes,
  FakeHandler? goals,
  List<Map<String, dynamic>> measurements = const [],
  FakeHandler? measurementsHandler,
  List<Map<String, dynamic>> targets = const [],
  void Function(FakeApi api)? more,
  Size? size,
  String locale = 'en',
}) => pumpCoach(
  t,
  location: '/coach/clients/c1',
  // Tall, so the sections below the overview card stay on screen.
  size: size ?? const Size(800, 3000),
  locale: locale,
  setup: (api) {
    clientRoutes(
      api,
      summary: summary,
      summaryHandler: summaryHandler,
      profile: profile,
      profileHandler: profileHandler,
      healthNotes: healthNotes,
      goals: goals,
      measurements: measurements,
      measurementsHandler: measurementsHandler,
      targets: targets,
    );
    more?.call(api);
  },
);
