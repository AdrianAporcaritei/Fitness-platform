import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';

/// A client's tasks. Failures are thrown as [ApiError].
class TasksRepository {
  TasksRepository(this._api);

  final ApiClient _api;

  /// Every open task, in the order to show them.
  Future<List<Task>> open(String clientId) =>
      apiCall(() => _api.openapi.listOpenTasks(clientId: clientId));

  /// Done and cancelled tasks, newest first; [page] is zero-based.
  Future<TaskPage> history(String clientId, int page, {int size = 20}) =>
      apiCall(
        () => _api.openapi.listTaskHistory(
          clientId: clientId,
          page: page,
          size: size,
        ),
      );

  Future<Task> create(String clientId, TaskRequest body) =>
      apiCall(() => _api.openapi.createTask(clientId: clientId, body: body));

  Future<Task> update(String clientId, String id, TaskRequest body) => apiCall(
    () => _api.openapi.updateTask(clientId: clientId, id: id, body: body),
  );

  Future<Task> cancel(String clientId, String id) =>
      apiCall(() => _api.openapi.cancelTask(clientId: clientId, id: id));

  Future<Task> complete(String clientId, String id) =>
      apiCall(() => _api.openapi.completeTask(clientId: clientId, id: id));

  Future<Task> reopen(String clientId, String id) =>
      apiCall(() => _api.openapi.reopenTask(clientId: clientId, id: id));
}

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepository(ref.watch(apiProvider)),
);

/// The signed-in client's current coach, null when they have none.
final myCoachIdProvider = FutureProvider.autoDispose<String?>((ref) async {
  final api = ref.watch(apiProvider);
  try {
    return (await apiCall(() => api.openapi.getMyCoach())).coachId;
  } on ApiError catch (e) {
    if (e.status == 404) return null;
    rethrow;
  }
}, retry: (_, _) => null);

/// The open tasks of a client. No automatic retry. Writes through
/// [TaskActions] refresh it.
final openTasksProvider = FutureProvider.autoDispose.family<List<Task>, String>(
  (ref, clientId) => ref.watch(tasksRepositoryProvider).open(clientId),
  retry: (_, _) => null,
);

class TaskHistoryState {
  const TaskHistoryState(this.items, this.hasMore);

  /// Newest first.
  final List<Task> items;
  final bool hasMore;
}

/// The loaded pages of a client's done and cancelled tasks.
class TaskHistory extends AsyncNotifier<TaskHistoryState> {
  TaskHistory(this.clientId);

  static const _size = 20;

  final String clientId;

  bool _loadingMore = false;

  /// Counted apart from the rows: dropped duplicates leave fewer rows than the
  /// pages fetched.
  int _nextPage = 1;

  /// Bumped by every [build]: an older page request is dropped.
  int _generation = 0;

  @override
  Future<TaskHistoryState> build() async {
    _generation++;
    _loadingMore = false;
    _nextPage = 1;
    final page = await ref
        .watch(tasksRepositoryProvider)
        .history(clientId, 0, size: _size);
    return TaskHistoryState(page.items, page.totalPages > 1);
  }

  /// Appends the next page. Rethrows failures (the state keeps what was
  /// loaded).
  Future<void> loadMore() async {
    final current = state.value;
    if (state.isLoading ||
        current == null ||
        !current.hasMore ||
        _loadingMore) {
      return;
    }
    _loadingMore = true;
    final generation = _generation;
    try {
      final page = await ref
          .read(tasksRepositoryProvider)
          .history(clientId, _nextPage, size: _size);
      if (!ref.mounted || generation != _generation) return;
      _nextPage = page.page + 1;
      // A task closed in the meantime pushes older ones down a page.
      final known = {for (final t in current.items) t.id};
      state = AsyncData(
        TaskHistoryState([
          ...current.items,
          ...page.items.where((t) => !known.contains(t.id)),
        ], page.page + 1 < page.totalPages),
      );
    } finally {
      if (generation == _generation) _loadingMore = false;
    }
  }
}

final taskHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<TaskHistory, TaskHistoryState, String>(
      TaskHistory.new,
      retry: (_, _) => null,
    );

/// Writes to a client's tasks; each one refreshes both lists once it succeeds.
class TaskActions {
  TaskActions(this._ref);

  final Ref _ref;

  TasksRepository get _repo => _ref.read(tasksRepositoryProvider);

  Future<void> create(String clientId, TaskRequest body) =>
      _write(clientId, () => _repo.create(clientId, body));

  Future<void> update(String clientId, String id, TaskRequest body) =>
      _write(clientId, () => _repo.update(clientId, id, body));

  Future<void> cancel(String clientId, String id) =>
      _write(clientId, () => _repo.cancel(clientId, id));

  Future<void> complete(String clientId, String id) =>
      _write(clientId, () => _repo.complete(clientId, id));

  Future<void> reopen(String clientId, String id) =>
      _write(clientId, () => _repo.reopen(clientId, id));

  Future<void> _write(String clientId, Future<Task> Function() request) async {
    await request();
    _ref.invalidate(openTasksProvider(clientId));
    _ref.invalidate(taskHistoryProvider(clientId));
  }
}

final taskActionsProvider = Provider<TaskActions>(TaskActions.new);
