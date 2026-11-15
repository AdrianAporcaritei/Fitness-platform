import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/nutrition/foods/food_list_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('withScopeResetsPage', () {
    const q = FoodListQuery(search: 'oat', page: 3, clientId: 'c1');
    final next = q.withScope(FoodListScope.valueLibrary);
    expect(next.page, 0);
    expect(next.search, 'oat');
    expect(next.clientId, 'c1');
    expect(next.scope, FoodListScope.valueLibrary);
  });

  test('toQueryParametersOmitsAll', () {
    expect(const FoodListQuery().toQueryParameters(), isEmpty);
    expect(const FoodListQuery(scope: FoodListScope.mine).toQueryParameters(), {
      'scope': 'mine',
    });
    expect(
      const FoodListQuery(scope: FoodListScope.valueLibrary)
          .toQueryParameters(),
      {'scope': 'library'},
    );
  });

  test('fromUriReadsScope', () {
    expect(
      FoodListQuery.fromUri(Uri.parse('/x?scope=library')).scope,
      FoodListScope.valueLibrary,
    );
    expect(
      FoodListQuery.fromUri(Uri.parse('/x?scope=mine')).scope,
      FoodListScope.mine,
    );
    expect(
      FoodListQuery.fromUri(Uri.parse('/x?scope=bogus')).scope,
      FoodListScope.all,
    );
  });
}
