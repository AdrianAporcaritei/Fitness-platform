import 'package:ana_fit_lab/features/nutrition/recipes/recipe_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('urlRoundTrip', () {
    const q = RecipeListQuery(search: 'oat', page: 2);
    expect(q.toQueryParameters(), {'q': 'oat', 'page': '3'});
    final back = RecipeListQuery.fromUri(
      Uri(path: '/x', queryParameters: q.toQueryParameters()),
    );
    expect(back, q);
    expect(back.hashCode, q.hashCode);
  });

  test('defaultsLeftOutAndBadPageIgnored', () {
    expect(const RecipeListQuery().toQueryParameters(), isEmpty);
    expect(
      RecipeListQuery.fromUri(Uri.parse('/x?page=abc')),
      const RecipeListQuery(),
    );
    expect(RecipeListQuery.fromUri(Uri.parse('/x?page=0')).page, 0);
  });

  test('withSearchResetsPage', () {
    final next = const RecipeListQuery(search: 'a', page: 3).withSearch('b');
    expect(next, const RecipeListQuery(search: 'b'));
    expect(const RecipeListQuery().withPage(4).page, 4);
  });
}
