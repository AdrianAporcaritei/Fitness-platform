import 'package:ana_fit_lab/features/coach/workouts/plans/plan_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults are left out of the query parameters', () {
    expect(const PlanListQuery().toQueryParameters(), isEmpty);
  });

  test('round-trips search and page through the URI', () {
    const query = PlanListQuery(search: 'strength', page: 2);
    final params = query.toQueryParameters();
    expect(params, {'q': 'strength', 'page': '3'});
    expect(PlanListQuery.fromUri(Uri(queryParameters: params)), query);
  });

  test('a bad page falls back to the first page', () {
    expect(PlanListQuery.fromUri(Uri.parse('/x?page=abc')).page, 0);
    expect(PlanListQuery.fromUri(Uri.parse('/x?page=0')).page, 0);
  });

  test('a new search starts at the first page', () {
    expect(const PlanListQuery(search: 'a', page: 3).withSearch('b').page, 0);
  });
}
