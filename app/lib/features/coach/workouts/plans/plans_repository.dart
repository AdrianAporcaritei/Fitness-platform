import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import 'plan_list_query.dart';

/// The coach's workout plans. Failures are thrown as [ApiError].
class PlansRepository {
  PlansRepository(this._api);

  final ApiClient _api;

  Future<WorkoutPlanPage> list(PlanListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listWorkoutPlans(
        q: search.isEmpty ? null : search,
        page: query.page,
        size: PlanListQuery.pageSize,
        kind: query.clients ? WorkoutPlanKind.client : WorkoutPlanKind.template,
        clientId: query.clients ? query.clientId : null,
      ),
    );
  }

  Future<WorkoutPlan> get(String id) =>
      apiCall(() => _api.openapi.getWorkoutPlan(id: id));

  Future<WorkoutPlan> create(WorkoutPlanRequest body) =>
      apiCall(() => _api.openapi.createWorkoutPlan(body: body));

  Future<WorkoutPlan> update(String id, WorkoutPlanRequest body) =>
      apiCall(() => _api.openapi.updateWorkoutPlan(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteWorkoutPlan(id: id));

  Future<WorkoutPlan> duplicate(String id) =>
      apiCall(() => _api.openapi.duplicateWorkoutPlan(id: id));

  Future<WorkoutPlan> assign(
    String templateId, {
    required String clientId,
    required DateTime startDate,
  }) => apiCall(
    () => _api.openapi.assignWorkoutPlan(
      id: templateId,
      body: AssignWorkoutPlanRequest(clientId: clientId, startDate: startDate),
    ),
  );

  Future<WorkoutPlan> end(String id) =>
      apiCall(() => _api.openapi.endWorkoutPlan(id: id));

  Future<WorkoutPlan> changeStart(String id, DateTime startDate) => apiCall(
    () => _api.openapi.changeWorkoutPlanStart(
      id: id,
      body: ChangePlanStartRequest(startDate: startDate),
    ),
  );

  Future<WorkoutPlan> addWorkout(
    String planId, {
    required String libraryWorkoutId,
    required int dayIndex,
  }) => apiCall(
    () => _api.openapi.addPlanWorkout(
      id: planId,
      body: AddPlanWorkoutRequest(
        libraryWorkoutId: libraryWorkoutId,
        dayIndex: dayIndex,
      ),
    ),
  );

  Future<PlanWorkout> getWorkout(String planId, String workoutId) => apiCall(
    () => _api.openapi.getPlanWorkout(id: planId, workoutId: workoutId),
  );

  Future<PlanWorkout> updateWorkout(
    String planId,
    String workoutId,
    WorkoutRequest body,
  ) => apiCall(
    () => _api.openapi.updatePlanWorkout(
      id: planId,
      workoutId: workoutId,
      body: body,
    ),
  );

  Future<WorkoutPlan> moveWorkout(
    String planId,
    String workoutId,
    int dayIndex,
  ) => apiCall(
    () => _api.openapi.movePlanWorkout(
      id: planId,
      workoutId: workoutId,
      body: MovePlanWorkoutRequest(dayIndex: dayIndex),
    ),
  );

  Future<WorkoutPlan> removeWorkout(String planId, String workoutId) => apiCall(
    () => _api.openapi.removePlanWorkout(id: planId, workoutId: workoutId),
  );

  Future<WorkoutPlan> addWeek(String planId) =>
      apiCall(() => _api.openapi.addPlanWeek(id: planId));

  Future<WorkoutPlan> duplicateWeek(String planId, int week) =>
      apiCall(() => _api.openapi.duplicatePlanWeek(id: planId, week: week));

  Future<WorkoutPlan> deleteWeek(String planId, int week) =>
      apiCall(() => _api.openapi.deletePlanWeek(id: planId, week: week));
}

final plansRepositoryProvider = Provider<PlansRepository>(
  (ref) => PlansRepository(ref.watch(apiProvider)),
);

/// One page of plans. No automatic retry: the page shows the error and a Retry
/// button instead. Refresh after a change with `ref.invalidate`.
final planListProvider = FutureProvider.autoDispose
    .family<WorkoutPlanPage, PlanListQuery>(
      (ref, query) => ref.watch(plansRepositoryProvider).list(query),
      retry: (_, _) => null,
    );

/// One plan by id. No automatic retry.
final planProvider = FutureProvider.autoDispose.family<WorkoutPlan, String>(
  (ref, id) => ref.watch(plansRepositoryProvider).get(id),
  retry: (_, _) => null,
);

/// One workout of a plan. No automatic retry.
final planWorkoutProvider = FutureProvider.autoDispose
    .family<PlanWorkout, ({String planId, String workoutId})>(
      (ref, key) => ref
          .watch(plansRepositoryProvider)
          .getWorkout(key.planId, key.workoutId),
      retry: (_, _) => null,
    );
