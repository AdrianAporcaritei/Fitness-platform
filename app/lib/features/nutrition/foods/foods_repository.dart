import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/locale/locale_controller.dart';
import 'food_list_query.dart';

/// The foods the caller can see and the ones they own. Failures are thrown as
/// [ApiError].
class FoodsRepository {
  FoodsRepository(this._api);

  final ApiClient _api;

  Future<FoodPage> list(FoodListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listFoods(
        q: search.isEmpty ? null : search,
        clientId: query.clientId,
        scope: query.scope,
        page: query.page,
        size: FoodListQuery.pageSize,
      ),
    );
  }

  Future<Food> create(FoodRequest body) =>
      apiCall(() => _api.openapi.createFood(body: body));

  Future<Food> update(String id, FoodRequest body) =>
      apiCall(() => _api.openapi.updateFood(id: id, body: body));

  /// Copies a library food into the caller's own foods.
  Future<Food> copy(String id) => apiCall(() => _api.openapi.copyFood(id: id));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteFood(id: id));
}

final foodsRepositoryProvider = Provider<FoodsRepository>(
  (ref) => FoodsRepository(ref.watch(apiProvider)),
);

/// One page of foods. No automatic retry: the page shows the error and a
/// Retry button instead. Refresh after a change with `ref.invalidate`.
final foodListProvider = FutureProvider.autoDispose
    .family<FoodPage, FoodListQuery>((ref, query) {
      // Library food names follow the UI language (sent as Accept-Language).
      ref.watch(localeControllerProvider);
      return ref.watch(foodsRepositoryProvider).list(query);
    }, retry: (_, _) => null);
