import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/coach/dashboard/dashboard_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/app_container.dart';
import '../../../support/fake_api.dart';

const _dashboardJson = {
  'clients': {'active': 3, 'paused': 1, 'invited': 2},
  'week': {'workoutsCompleted': 4, 'workoutsScheduled': 9},
  'foodToday': {'logged': 2, 'withTarget': 3},
  'today': [
    {
      'clientId': 'c1',
      'clientName': 'Ana Pop',
      'workout': {
        'id': 'w1',
        'name': 'Legs',
        'scheduledDate': '2026-12-12',
        'startTime': '09:30',
        'durationMinutes': 60,
        'status': 'PLANNED',
        'missed': false,
        'planName': null,
        'exerciseCount': 5,
        'setCount': 15,
        'doneSetCount': 0,
        'perceivedExertion': null,
        'rating': null,
      },
    },
  ],
  'attention': [
    {
      'kind': 'CLIENT',
      'id': 'c2',
      'name': 'Ion Rus',
      'reasons': [
        {
          'type': 'MISSED_WORKOUTS',
          'count': 2,
          'ofDays': null,
          'since': '2026-12-01',
        },
      ],
    },
  ],
};

void main() {
  test('fetchesDashboard', () async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(
      'GET',
      '/coach/dashboard',
      (_) => FakeResponse.json(200, _dashboardJson),
    );

    final dashboard = await container
        .read(dashboardRepositoryProvider)
        .dashboard();

    expect(dashboard.clients.active, 3);
    expect(dashboard.attention.single.name, 'Ion Rus');
    expect(
      dashboard.attention.single.reasons.single.type,
      AttentionReasonType.missedWorkouts,
    );
    expect(dashboard.today.single.clientName, 'Ana Pop');
    expect(dashboard.today.single.workout.status, WorkoutStatus.planned);
  });
}
