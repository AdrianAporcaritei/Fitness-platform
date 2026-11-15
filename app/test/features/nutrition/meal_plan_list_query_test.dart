import 'package:ana_fit_lab/features/nutrition/meal_plans/meal_plan_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('urlRoundTrip', () {
    const q = MealPlanListQuery(search: 'cut', page: 2);
    expect(q.toQueryParameters(), {'q': 'cut', 'page': '3'});
    final back = MealPlanListQuery.fromUri(
      Uri(path: '/x', queryParameters: q.toQueryParameters()),
    );
    expect(back, q);
    expect(back.hashCode, q.hashCode);
  });

  test('defaultsLeftOutAndBadPageIgnored', () {
    expect(const MealPlanListQuery().toQueryParameters(), isEmpty);
    expect(
      MealPlanListQuery.fromUri(Uri.parse('/x?page=abc')),
      const MealPlanListQuery(),
    );
  });

  test('withSearchResetsPage', () {
    final next = const MealPlanListQuery(search: 'a', page: 3).withSearch('b');
    expect(next, const MealPlanListQuery(search: 'b'));
    expect(const MealPlanListQuery().withPage(4).page, 4);
  });
}
