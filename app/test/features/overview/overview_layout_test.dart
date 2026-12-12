import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../client_profile/client_test_support.dart';

final _long60 = 'Very long name ' * 4;

/// Three workouts, a 60-character exercise name and a 60-character meal name.
Map<String, dynamic> _heavyOverview() {
  expect(_long60.length, 60);
  return clientOverviewJson(
    mealName: _long60,
    exercises: [
      {'name': _long60, 'sets': 4, 'reps': 6, 'kg': 90},
    ],
    workouts: [
      for (final i in [1, 2, 3])
        clientWorkoutSummaryJson(id: 'w$i', name: 'Workout $i'),
    ],
  );
}

void main() {
  const phone = Size(390, 844);

  testWidgets('overviewFitsAt390 on the client home', (t) async {
    await pumpClientApp(
      t,
      location: '/home',
      size: phone,
      setup: (api) => api.on(
        'GET',
        '/clients/11111111-1111-1111-1111-111111111111/overview',
        (_) => FakeResponse.json(200, _heavyOverview()),
      ),
    );
    await t.scrollUntilVisible(find.text('Workout 3'), 300);
    expect(find.text('Workout 3'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('overviewFitsAt390 on the coach page', (t) async {
    await openClient(
      t,
      size: phone,
      more: (api) => api.on(
        'GET',
        '/clients/c1/overview',
        (_) => FakeResponse.json(200, _heavyOverview()),
      ),
    );
    await t.scrollUntilVisible(find.text('Workout 3'), 300);
    expect(find.text('Workout 3'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
