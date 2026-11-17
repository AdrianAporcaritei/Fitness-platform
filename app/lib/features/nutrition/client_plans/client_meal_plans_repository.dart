import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/locale/locale_controller.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';

/// A client's dated meal plans and days. Failures are thrown as [ApiError].
class ClientMealPlansRepository {
  ClientMealPlansRepository(this._api);

  final ApiClient _api;

  Future<ClientMealPlan> assign(
    String templateId,
    AssignMealPlanRequest body,
  ) => apiCall(() => _api.openapi.assignMealPlan(id: templateId, body: body));

  Future<List<ClientMealPlan>> list(String clientId) =>
      apiCall(() => _api.openapi.listClientMealPlans(clientId: clientId));

  /// Daily totals between [from] and [to] (both or neither; neither means the
  /// server's current week).
  Future<MealDayRange> days(String clientId, {DateTime? from, DateTime? to}) =>
      apiCall(
        () => _api.openapi.listClientMealDays(
          clientId: clientId,
          from: from == null ? null : isoDate(from),
          to: to == null ? null : isoDate(to),
        ),
      );

  Future<ClientMealDay> day(String clientId, DateTime date) => apiCall(
    () =>
        _api.openapi.getClientMealDay(clientId: clientId, date: isoDate(date)),
  );

  Future<ClientMealPlan> end(String clientId, String planId) => apiCall(
    () => _api.openapi.endClientMealPlan(clientId: clientId, id: planId),
  );

  Future<void> delete(String clientId, String planId) => apiCall(
    () => _api.openapi.deleteClientMealPlan(clientId: clientId, id: planId),
  );
}

final clientMealPlansRepositoryProvider = Provider<ClientMealPlansRepository>(
  (ref) => ClientMealPlansRepository(ref.watch(apiProvider)),
);

/// The client's meal plans, newest first. No automatic retry.
final clientMealPlansProvider = FutureProvider.autoDispose
    .family<List<ClientMealPlan>, String>((ref, clientId) {
      return ref.watch(clientMealPlansRepositoryProvider).list(clientId);
    }, retry: (_, _) => null);

/// Daily totals of one week; a null [weekStart] is the server's current week.
final mealDayRangeProvider = FutureProvider.autoDispose
    .family<MealDayRange, ({String clientId, DateTime? weekStart})>((ref, key) {
      final start = key.weekStart;
      return ref
          .watch(clientMealPlansRepositoryProvider)
          .days(
            key.clientId,
            from: start,
            to: start == null ? null : addDays(start, 6),
          );
    }, retry: (_, _) => null);

/// One day with its meals. Food names follow the UI language, so it watches
/// the locale.
final clientMealDayProvider = FutureProvider.autoDispose
    .family<ClientMealDay, ({String clientId, DateTime date})>((ref, key) {
      ref.watch(localeControllerProvider);
      return ref
          .watch(clientMealPlansRepositoryProvider)
          .day(key.clientId, key.date);
    }, retry: (_, _) => null);
