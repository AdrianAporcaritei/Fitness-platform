import 'package:ana_fit_lab/features/overview/overview_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';

const _overviewJson = {
  'date': '2026-12-09',
  'today': '2026-12-09',
  'weekStart': '2026-12-07',
  'canAct': true,
  'inProgress': null,
  'day': {
    'eaten': {'kcal': 0, 'proteinG': 0, 'carbsG': 0, 'fatG': 0, 'fibreG': 0},
    'target': null,
    'meals': [],
    'extras': {'count': 0, 'kcal': 0},
    'workouts': [],
    'missed': [],
  },
  'week': {
    'days': [],
    'workoutsCompleted': 0,
    'workoutsScheduled': 0,
    'next': null,
  },
  'weight': null,
};

void main() {
  Future<(FakeApi, OverviewRepository)> setup() async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(
      'GET',
      '/clients/c1/overview',
      (_) => FakeResponse.json(200, _overviewJson),
    );
    return (api, container.read(overviewRepositoryProvider));
  }

  test('sendsIsoDate', () async {
    final (api, repo) = await setup();
    await repo.overview('c1', date: DateTime(2026, 12, 9));
    expect(api.requests.single.queryParameters, {'date': '2026-12-09'});
  });

  test('omitsDateWhenNull', () async {
    final (api, repo) = await setup();
    await repo.overview('c1');
    expect(api.requests.single.queryParameters, isEmpty);
  });
}
