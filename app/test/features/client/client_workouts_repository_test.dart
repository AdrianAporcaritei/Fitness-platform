import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/client/client_workouts_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  late FakeApi api;
  late ClientWorkoutsRepository repo;

  setUp(() async {
    api = FakeApi();
    final container = await makeContainer(api: api);
    repo = container.read(clientWorkoutsRepositoryProvider);
  });

  test('today: GET /me/workouts/today', () async {
    api.on(
      'GET',
      '/me/workouts/today',
      (_) => FakeResponse.json(200, clientTodayJson()),
    );
    final today = await repo.today();
    expect(today.canAct, isTrue);
    expect(api.count('GET', '/me/workouts/today'), 1);
  });

  test('upcoming and history: page and size 20', () async {
    api.on(
      'GET',
      '/me/workouts/upcoming',
      (_) => FakeResponse.json(200, clientWorkoutPageJson()),
    );
    api.on(
      'GET',
      '/me/workouts/history',
      (_) => FakeResponse.json(200, clientWorkoutPageJson()),
    );
    await repo.upcoming(2);
    await repo.history(3);
    expect(api.requests[0].queryParameters, {'page': 2, 'size': 20});
    expect(api.requests[1].queryParameters, {'page': 3, 'size': 20});
  });

  test('get: GET /me/workouts/{id}', () async {
    api.on(
      'GET',
      '/me/workouts/w1',
      (_) => FakeResponse.json(200, clientWorkoutJson()),
    );
    expect((await repo.get('w1')).id, 'w1');
  });

  test('start and cancel: POST without a body', () async {
    api.on(
      'POST',
      '/me/workouts/w1/start',
      (_) => FakeResponse.json(200, clientWorkoutJson(status: 'IN_PROGRESS')),
    );
    api.on(
      'POST',
      '/me/workouts/w1/cancel',
      (_) => FakeResponse.json(200, clientWorkoutJson()),
    );
    await repo.start('w1');
    await repo.cancel('w1');
    expect(api.count('POST', '/me/workouts/w1/start'), 1);
    expect(api.count('POST', '/me/workouts/w1/cancel'), 1);
  });

  test('skip sends an explicit body, with or without a reason', () async {
    api.on(
      'POST',
      '/me/workouts/w1/skip',
      (_) => FakeResponse.json(200, clientWorkoutJson(status: 'SKIPPED')),
    );
    await repo.skip('w1', 'Sick');
    await repo.skip('w1', null);
    expect(api.requests[0].data, {'reason': 'Sick'});
    expect(api.requests[1].data, isA<Map<dynamic, dynamic>>());
  });

  test('finish sends the optional fields as a body', () async {
    api.on(
      'POST',
      '/me/workouts/w1/finish',
      (_) => FakeResponse.json(200, clientWorkoutJson(status: 'COMPLETED')),
    );
    await repo.finish('w1', effort: 7, rating: 4, comment: 'Good');
    await repo.finish('w1');
    expect(api.requests[0].data, {
      'perceivedExertion': 7,
      'rating': 4,
      'comment': 'Good',
    });
    expect(api.requests[1].data, isA<Map<dynamic, dynamic>>());
  });

  test('rate: POST /me/workouts/{id}/feedback', () async {
    api.on(
      'POST',
      '/me/workouts/w1/feedback',
      (_) => FakeResponse.json(200, clientWorkoutJson(rating: 5)),
    );
    await repo.rate('w1', 5);
    expect(api.requests.single.data, {'rating': 5});
  });

  test('logSet: PUT /me/workouts/{id}/sets/{setId}', () async {
    api.on(
      'PUT',
      '/me/workouts/w1/sets/set1',
      (_) => FakeResponse.json(200, clientWorkoutSetJson(id: 'set1')),
    );
    final set = await repo.logSet(
      'w1',
      'set1',
      const LogSetRequest(done: true, actualReps: 8),
    );
    expect(set.id, 'set1');
    expect(api.requests.single.data, containsPair('done', true));
  });
}
