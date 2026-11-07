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

  test('round-trips the client kind and client filter', () {
    final query = PlanListQuery.fromUri(
      Uri.parse('/x?kind=client&client=c1&q=x'),
    );
    expect(query.clients, isTrue);
    expect(query.clientId, 'c1');
    expect(query.search, 'x');
    expect(query.toQueryParameters(), {
      'kind': 'client',
      'client': 'c1',
      'q': 'x',
    });
  });

  test('a new search keeps kind and client', () {
    const query = PlanListQuery(clients: true, clientId: 'c1', page: 2);
    final next = query.withSearch('b');
    expect(next.clients, isTrue);
    expect(next.clientId, 'c1');
    expect(next.page, 0);
  });
}
