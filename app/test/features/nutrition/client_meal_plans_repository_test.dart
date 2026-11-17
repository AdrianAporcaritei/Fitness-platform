import 'package:ana_fit_lab/features/nutrition/client_plans/client_meal_plans_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';

void main() {
  test(
    'days sends from and to as yyyy-MM-dd; none for the default week',
    () async {
      final api = FakeApi();
      final container = await makeContainer(api: api);
      api.on(
        'GET',
        '/clients/c1/meal-days',
        (_) => FakeResponse.json(200, {
          'today': '2026-10-11',
          'from': '2026-10-05',
          'to': '2026-10-11',
          'days': [],
        }),
      );
      final repo = container.read(clientMealPlansRepositoryProvider);
      await repo.days('c1');
      await repo.days(
        'c1',
        from: DateTime(2026, 10, 5),
        to: DateTime(2026, 10, 11),
      );
      final q = api.requests.map((r) => r.queryParameters).toList();
      expect(q[0], isEmpty);
      expect(q[1], {'from': '2026-10-05', 'to': '2026-10-11'});
    },
  );

  test('day puts a yyyy-MM-dd date in the path', () async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(
      'GET',
      '/clients/c1/meal-days/2026-10-05',
      (_) => FakeResponse.problem(404, 'MEAL_DAY_NOT_FOUND'),
    );
    final repo = container.read(clientMealPlansRepositoryProvider);
    await expectLater(repo.day('c1', DateTime(2026, 10, 5)), throwsA(anything));
    expect(
      api.requests.single.path,
      endsWith('/clients/c1/meal-days/2026-10-05'),
    );
  });
}
