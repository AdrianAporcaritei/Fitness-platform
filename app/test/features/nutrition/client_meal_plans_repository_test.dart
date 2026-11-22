import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/features/nutrition/client_plans/client_meal_plans_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import 'client_meal_day_support.dart';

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

  group('edits', () {
    Future<(FakeApi, ClientMealPlansRepository)> setup(
      String method,
      String path,
    ) async {
      final api = FakeApi();
      final container = await makeContainer(api: api);
      api.on(
        method,
        path,
        (_) => FakeResponse.json(
          200,
          clientMealDayJson(date: '2026-11-18', today: '2026-11-18'),
        ),
      );
      return (api, container.read(clientMealPlansRepositoryProvider));
    }

    test('patchItem PATCHes the item with the body', () async {
      final (api, repo) = await setup('PATCH', '/clients/c1/meal-items/i1');
      final day = await repo.patchItem(
        'c1',
        'i1',
        const MealItemPatch(quantityG: 90),
      );
      expect(day.planId, 'cp1');
      expect(api.requests.single.method, 'PATCH');
      expect(api.requests.single.path, endsWith('/clients/c1/meal-items/i1'));
      expect(api.requests.single.data['quantityG'], 90);
    });

    test('deleteIngredient DELETEs the ingredient', () async {
      final (api, repo) = await setup(
        'DELETE',
        '/clients/c1/meal-item-ingredients/g1',
      );
      await repo.deleteIngredient('c1', 'g1');
      expect(api.requests.single.method, 'DELETE');
      expect(
        api.requests.single.path,
        endsWith('/clients/c1/meal-item-ingredients/g1'),
      );
    });

    test('addMeal POSTs to the day with a yyyy-MM-dd date', () async {
      final (api, repo) = await setup(
        'POST',
        '/clients/c1/meal-days/2026-11-18/meals',
      );
      await repo.addMeal(
        'c1',
        DateTime(2026, 11, 18),
        const ClientMealRequest(mealType: MealType.lunch),
      );
      expect(api.requests.single.method, 'POST');
      expect(
        api.requests.single.path,
        endsWith('/clients/c1/meal-days/2026-11-18/meals'),
      );
      expect(api.requests.single.data['mealType'], 'LUNCH');
    });
  });
}
