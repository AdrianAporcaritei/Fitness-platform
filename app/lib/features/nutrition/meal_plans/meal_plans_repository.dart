import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/locale/locale_controller.dart';
import 'meal_plan_list_query.dart';

/// The coach's meal-plan templates. Failures are thrown as [ApiError].
class MealPlansRepository {
  MealPlansRepository(this._api);

  final ApiClient _api;

  Future<MealPlanPage> list(MealPlanListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listMealPlans(
        q: search.isEmpty ? null : search,
        page: query.page,
        size: MealPlanListQuery.pageSize,
      ),
    );
  }

  Future<MealPlan> get(String id) =>
      apiCall(() => _api.openapi.getMealPlan(id: id));

  Future<MealPlan> create(MealPlanCreateRequest body) =>
      apiCall(() => _api.openapi.createMealPlan(body: body));

  Future<MealPlan> updateDetails(String id, MealPlanDetailsRequest body) =>
      apiCall(() => _api.openapi.updateMealPlan(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteMealPlan(id: id));

  Future<MealPlan> duplicate(String id) =>
      apiCall(() => _api.openapi.duplicateMealPlan(id: id));

  Future<MealPlan> addDay(String id) =>
      apiCall(() => _api.openapi.addMealPlanDay(id: id));

  Future<MealPlan> duplicateDay(String id, int dayIndex) => apiCall(
    () => _api.openapi.duplicateMealPlanDay(id: id, dayIndex: dayIndex),
  );

  Future<MealPlan> deleteDay(String id, int dayIndex) =>
      apiCall(() => _api.openapi.deleteMealPlanDay(id: id, dayIndex: dayIndex));

  Future<MealPlan> saveDay(String id, int dayIndex, MealPlanDayRequest body) =>
      apiCall(
        () => _api.openapi.saveMealPlanDay(
          id: id,
          dayIndex: dayIndex,
          body: body,
        ),
      );
}

final mealPlansRepositoryProvider = Provider<MealPlansRepository>(
  (ref) => MealPlansRepository(ref.watch(apiProvider)),
);

/// One page of meal plans. No automatic retry: the page shows the error and
/// a Retry button. Refresh after a change with `ref.invalidate`.
final mealPlanListProvider = FutureProvider.autoDispose
    .family<MealPlanPage, MealPlanListQuery>((ref, query) {
      ref.watch(localeControllerProvider);
      return ref.watch(mealPlansRepositoryProvider).list(query);
    }, retry: (_, _) => null);

/// One meal plan with its days. Food names follow the UI language, so it
/// watches the locale. No automatic retry.
final mealPlanProvider = FutureProvider.autoDispose.family<MealPlan, String>((
  ref,
  id,
) {
  ref.watch(localeControllerProvider);
  return ref.watch(mealPlansRepositoryProvider).get(id);
}, retry: (_, _) => null);
