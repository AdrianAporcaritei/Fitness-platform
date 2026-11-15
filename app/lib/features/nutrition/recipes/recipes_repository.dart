import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/locale/locale_controller.dart';
import 'recipe_list_query.dart';

/// The coach's recipes. Failures are thrown as [ApiError].
class RecipesRepository {
  RecipesRepository(this._api);

  final ApiClient _api;

  Future<RecipePage> list(RecipeListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listRecipes(
        q: search.isEmpty ? null : search,
        page: query.page,
        size: RecipeListQuery.pageSize,
      ),
    );
  }

  Future<Recipe> get(String id) =>
      apiCall(() => _api.openapi.getRecipe(id: id));

  Future<Recipe> create(RecipeRequest body) =>
      apiCall(() => _api.openapi.createRecipe(body: body));

  Future<Recipe> update(String id, RecipeRequest body) =>
      apiCall(() => _api.openapi.updateRecipe(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteRecipe(id: id));
}

final recipesRepositoryProvider = Provider<RecipesRepository>(
  (ref) => RecipesRepository(ref.watch(apiProvider)),
);

/// One page of recipes. No automatic retry: the page shows the error and a
/// Retry button instead. Refresh after a change with `ref.invalidate`.
final recipeListProvider = FutureProvider.autoDispose
    .family<RecipePage, RecipeListQuery>((ref, query) {
      // Ingredient names follow the UI language (Accept-Language).
      ref.watch(localeControllerProvider);
      return ref.watch(recipesRepositoryProvider).list(query);
    }, retry: (_, _) => null);

/// One recipe with its ingredients. No automatic retry.
final recipeProvider = FutureProvider.autoDispose.family<Recipe, String>((
  ref,
  id,
) {
  ref.watch(localeControllerProvider);
  return ref.watch(recipesRepositoryProvider).get(id);
}, retry: (_, _) => null);
