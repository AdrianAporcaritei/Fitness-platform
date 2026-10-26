import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import 'workout_list_query.dart';

/// The coach's workout library. Failures are thrown as [ApiError].
class WorkoutsRepository {
  WorkoutsRepository(this._api);

  final ApiClient _api;

  Future<WorkoutListPage> list(WorkoutListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listWorkouts(
        q: search.isEmpty ? null : search,
        page: query.page,
        size: WorkoutListQuery.pageSize,
      ),
    );
  }

  Future<Workout> get(String id) =>
      apiCall(() => _api.openapi.getWorkout(id: id));

  Future<Workout> create(WorkoutRequest body) =>
      apiCall(() => _api.openapi.createWorkout(body: body));

  Future<Workout> update(String id, WorkoutRequest body) =>
      apiCall(() => _api.openapi.updateWorkout(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteWorkout(id: id));

  Future<Workout> duplicate(String id) =>
      apiCall(() => _api.openapi.duplicateWorkout(id: id));
}

final workoutsRepositoryProvider = Provider<WorkoutsRepository>(
  (ref) => WorkoutsRepository(ref.watch(apiProvider)),
);

/// One page of the library. No automatic retry: the page shows the error and a
/// Retry button instead. Refresh after a change with `ref.invalidate`.
final workoutListProvider = FutureProvider.autoDispose
    .family<WorkoutListPage, WorkoutListQuery>(
      (ref, query) => ref.watch(workoutsRepositoryProvider).list(query),
      retry: (_, _) => null,
    );

/// One workout by id. No automatic retry.
final workoutProvider = FutureProvider.autoDispose.family<Workout, String>(
  (ref, id) => ref.watch(workoutsRepositoryProvider).get(id),
  retry: (_, _) => null,
);
