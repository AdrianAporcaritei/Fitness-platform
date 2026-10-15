import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import 'exercise_list_query.dart';

/// The coach's exercise library. Failures are thrown as [ApiError].
class ExercisesRepository {
  ExercisesRepository(this._api);

  final ApiClient _api;

  Future<ExerciseListPage> list(ExerciseListQuery query) {
    final search = query.search.trim();
    return apiCall(
      () => _api.openapi.listExercises(
        q: search.isEmpty ? null : search,
        muscle: query.muscle,
        equipment: query.equipment,
        scope: query.scope,
        page: query.page,
        size: ExerciseListQuery.pageSize,
      ),
    );
  }

  Future<Exercise> get(String id) =>
      apiCall(() => _api.openapi.getExercise(id: id));

  Future<Exercise> create(ExerciseRequest body) =>
      apiCall(() => _api.openapi.createExercise(body: body));

  Future<Exercise> update(String id, ExerciseRequest body) =>
      apiCall(() => _api.openapi.updateExercise(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteExercise(id: id));

  Future<Exercise> duplicate(String id) =>
      apiCall(() => _api.openapi.duplicateExercise(id: id));
}

final exercisesRepositoryProvider = Provider<ExercisesRepository>(
  (ref) => ExercisesRepository(ref.watch(apiProvider)),
);

/// One page of the library. No automatic retry: the page shows the error and a
/// Retry button instead. Refresh after a change with `ref.invalidate`.
final exerciseListProvider = FutureProvider.autoDispose
    .family<ExerciseListPage, ExerciseListQuery>(
      (ref, query) => ref.watch(exercisesRepositoryProvider).list(query),
      retry: (_, _) => null,
    );

/// One exercise by id (also the coach's deleted ones). No automatic retry.
final exerciseProvider = FutureProvider.autoDispose.family<Exercise, String>(
  (ref, id) => ref.watch(exercisesRepositoryProvider).get(id),
  retry: (_, _) => null,
);
