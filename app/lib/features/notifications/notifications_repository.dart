import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
// The generated model of the same name only carries the count.
import '../../core/api/generated/export.dart' hide UnreadNotificationCount;
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/time.dart';

/// In-app notifications over REST. Failures are thrown as [ApiError].
class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  /// Newest first; [page] is zero-based.
  Future<NotificationPage> page(int page, {int size = 20}) =>
      apiCall(() => _api.openapi.listNotifications(page: page, size: size));

  Future<int> unreadCount() async =>
      (await apiCall(() => _api.openapi.getUnreadNotificationCount())).count;

  Future<void> markRead(String id) =>
      apiCall(() => _api.openapi.markNotificationRead(id: id));

  Future<void> markAllRead() =>
      apiCall(() => _api.openapi.markAllNotificationsRead());
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiProvider)),
);

String? _signedInUserId(Ref ref) => ref.watch(
  authControllerProvider.select((a) => a is SignedIn ? a.user.id : null),
);

/// Unread notifications (bell badge), for the signed-in user: another user in
/// the same tab refetches (0 while signed out).
class UnreadNotificationCount extends AsyncNotifier<int> {
  /// A count pushed while [build] was fetching: it wins over the response.
  int? _pushed;

  @override
  Future<int> build() async {
    _pushed = null;
    if (_signedInUserId(ref) == null) return 0;
    final count = await ref
        .watch(notificationsRepositoryProvider)
        .unreadCount();
    return _pushed ?? count;
  }

  /// The count pushed over the socket.
  void set(int count) {
    _pushed = count;
    state = AsyncData(count);
  }
}

final unreadNotificationCountProvider =
    AsyncNotifierProvider<UnreadNotificationCount, int>(
      UnreadNotificationCount.new,
      retry: (_, _) => null,
    );

class NotificationListState {
  const NotificationListState(this.items, this.hasMore);

  /// Newest first.
  final List<AppNotification> items;
  final bool hasMore;
}

/// The notification page's rows: loaded pages plus live arrivals, one row per
/// notification id.
class NotificationList extends AsyncNotifier<NotificationListState> {
  static const _size = 20;

  /// Live notifications that arrived while the first page was (re)loading.
  final _pending = <AppNotification>[];
  bool _loadingMore = false;

  /// Bumped by every [build]: an older page request is dropped.
  int _generation = 0;

  NotificationsRepository get _repo =>
      ref.read(notificationsRepositoryProvider);

  @override
  Future<NotificationListState> build() async {
    _generation++;
    _pending.clear();
    _loadingMore = false;
    if (_signedInUserId(ref) == null) {
      return const NotificationListState([], false);
    }
    final page = await ref
        .watch(notificationsRepositoryProvider)
        .page(0, size: _size);
    var items = page.items;
    for (final n in _pending) {
      items = _onTop(items, n);
    }
    _pending.clear();
    return NotificationListState(items, page.totalPages > 1);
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
      // From the number of loaded rows, not of loaded pages: live arrivals
      // push older rows down, and the overlap is dropped by id.
      final page = await _repo.page(current.items.length ~/ _size, size: _size);
      if (!ref.mounted || generation != _generation) return;
      final latest = state.requireValue;
      final known = {for (final n in latest.items) n.id};
      state = AsyncData(
        NotificationListState([
          ...latest.items,
          ...page.items.where((n) => !known.contains(n.id)),
        ], page.page + 1 < page.totalPages),
      );
    } finally {
      if (generation == _generation) _loadingMore = false;
    }
  }

  /// A notification pushed over the socket: new, or a grouped one that
  /// surfaced again. Either way it goes on top.
  void onLive(AppNotification n) {
    final current = state.value;
    // (Re)loading: the page being fetched may not contain it yet.
    if (state.isLoading || current == null) {
      _pending.add(n);
      return;
    }
    state = AsyncData(
      NotificationListState(_onTop(current.items, n), current.hasMore),
    );
  }

  /// Notifications were read elsewhere (another tab), leaving [unreadCount].
  void onRead(int unreadCount) {
    // With some still unread the event does not say which rows were read; a
    // page being fetched may predate the read.
    if (unreadCount > 0 || state.isLoading) {
      ref.invalidateSelf();
      return;
    }
    _setRead(_loadedIds());
  }

  Future<void> markRead(String id) => _read({id}, () => _repo.markRead(id));

  Future<void> markAllRead() {
    // Rows arriving during the request may not be covered by it.
    return _read(_loadedIds(), _repo.markAllRead);
  }

  Set<String> _loadedIds() => {
    for (final n in state.value?.items ?? const <AppNotification>[]) n.id,
  };

  /// Sends a read request, then marks [ids] read and re-reads the badge (the
  /// socket may be down, so no push can be counted on).
  Future<void> _read(Set<String> ids, Future<void> Function() request) async {
    // A tap leaves the page at once: stay alive until the badge is refreshed.
    final link = ref.keepAlive();
    try {
      await request();
      if (!ref.mounted) return;
      ref.invalidate(unreadNotificationCountProvider);
      _setRead(ids);
    } finally {
      link.close();
    }
  }

  void _setRead(Set<String> ids) {
    final current = state.value;
    if (state.isLoading || current == null) return;
    final now = ref.read(nowProvider)().toUtc();
    state = AsyncData(
      NotificationListState([
        for (final n in current.items)
          n.readAt == null && ids.contains(n.id) ? n.copyWith(readAt: now) : n,
      ], current.hasMore),
    );
  }

  static List<AppNotification> _onTop(
    List<AppNotification> items,
    AppNotification n,
  ) => [n, ...items.where((i) => i.id != n.id)];
}

final notificationListProvider =
    AsyncNotifierProvider.autoDispose<NotificationList, NotificationListState>(
      NotificationList.new,
      retry: (_, _) => null,
    );
