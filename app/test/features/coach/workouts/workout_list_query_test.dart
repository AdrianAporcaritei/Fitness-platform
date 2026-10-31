import 'package:ana_fit_lab/features/coach/workouts/library/workout_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips search and page through the URL', () {
    final query = WorkoutListQuery.fromUri(Uri.parse('/x?q=push&page=2'));
    expect(query.search, 'push');
    expect(query.page, 1);
    expect(query.toQueryParameters(), {'q': 'push', 'page': '2'});
    expect(query, const WorkoutListQuery(search: 'push', page: 1));
    expect(
      query.hashCode,
      const WorkoutListQuery(search: 'push', page: 1).hashCode,
    );
  });

  test('defaults are left out of the URL', () {
    expect(const WorkoutListQuery().toQueryParameters(), isEmpty);
    expect(WorkoutListQuery.fromUri(Uri.parse('/x?page=0&page=x')).page, 0);
  });

  test('a new search starts at the first page', () {
    const query = WorkoutListQuery(page: 4, search: 'a');
    expect(query.withSearch('b').page, 0);
    expect(query.withSearch('b').search, 'b');
    expect(query.withPage(2).page, 2);
    expect(query.withPage(2).search, 'a');
    expect(WorkoutListQuery.pageSize, 20);
  });
}
