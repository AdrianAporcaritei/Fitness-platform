import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';

/// Coach–client chat over REST. Failures are thrown as [ApiError].
class MessagesRepository {
  MessagesRepository(this._api);

  final ApiClient _api;

  Future<List<Conversation>> conversations() =>
      apiCall(() => _api.openapi.listConversations());

  Future<int> unreadCount() async =>
      (await apiCall(() => _api.openapi.getUnreadMessageCount())).count;

  /// Newest first; [before] = a message id, for older pages.
  Future<MessagePage> messages(
    String conversationId, {
    String? before,
    int size = 50,
  }) => apiCall(
    () => _api.openapi.listMessages(
      conversationId: conversationId,
      before: before,
      size: size,
    ),
  );

  Future<Message> send(String conversationId, String body) => apiCall(
    () => _api.openapi.sendMessage(
      conversationId: conversationId,
      body: SendMessageRequest(body: body),
    ),
  );

  Future<void> markRead(String conversationId) => apiCall(
    () => _api.openapi.markConversationRead(conversationId: conversationId),
  );
}

final messagesRepositoryProvider = Provider<MessagesRepository>(
  (ref) => MessagesRepository(ref.watch(apiProvider)),
);

/// The caller's conversations, in the server's order.
final conversationsProvider = FutureProvider.autoDispose<List<Conversation>>(
  (ref) => ref.watch(messagesRepositoryProvider).conversations(),
  retry: (_, _) => null,
);

/// Unread messages across all conversations (menu badge), for the
/// signed-in user: another user in the same tab refetches (0 while signed
/// out).
final unreadMessageCountProvider = FutureProvider<int>((ref) async {
  final userId = ref.watch(
    authControllerProvider.select((a) => a is SignedIn ? a.user.id : null),
  );
  if (userId == null) return 0;
  return ref.watch(messagesRepositoryProvider).unreadCount();
}, retry: (_, _) => null);

class ThreadState {
  const ThreadState({
    required this.messages,
    required this.hasMore,
    this.loadingOlder = false,
  });

  /// Oldest first.
  final List<Message> messages;
  final bool hasMore;
  final bool loadingOlder;

  ThreadState copyWith({
    List<Message>? messages,
    bool? hasMore,
    bool? loadingOlder,
  }) => ThreadState(
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

/// One conversation: loaded pages plus live additions, de-duplicated by
/// message id (the sender gets its own message from REST and from the push,
/// in either order).
class ThreadController extends AsyncNotifier<ThreadState> {
  ThreadController(this.conversationId);

  final String conversationId;

  MessagesRepository get _repo => ref.read(messagesRepositoryProvider);

  /// Live messages and the latest read receipt that arrived while a page
  /// was (re)loading; merged into it at the end of [build].
  final _pendingLive = <Message>[];
  DateTime? _pendingRead;

  @override
  Future<ThreadState> build() async {
    final page = await ref
        .watch(messagesRepositoryProvider)
        .messages(conversationId);
    var messages = page.items.reversed.toList();
    for (final m in _pendingLive) {
      messages = _merged(messages, m);
    }
    _pendingLive.clear();
    final readAt = _pendingRead;
    _pendingRead = null;
    if (readAt != null) messages = _readUpTo(messages, readAt);
    return ThreadState(messages: messages, hasMore: page.hasMore);
  }

  /// Prepends the page before the oldest loaded message. Rethrows failures
  /// (the state keeps what was loaded).
  Future<void> loadOlder() async {
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.loadingOlder ||
        current.messages.isEmpty) {
      return;
    }
    state = AsyncData(current.copyWith(loadingOlder: true));
    try {
      final page = await _repo.messages(
        conversationId,
        before: current.messages.first.id,
      );
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      final known = {for (final m in latest.messages) m.id};
      final older = page.items.reversed.where((m) => !known.contains(m.id));
      state = AsyncData(
        ThreadState(
          messages: [...older, ...latest.messages],
          hasMore: page.hasMore,
        ),
      );
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? current).copyWith(loadingOlder: false),
        );
      }
      rethrow;
    }
  }

  /// Sends [body] and appends the returned message (unless the push already
  /// did). Rethrows failures.
  Future<Message> send(String body) async {
    final message = await _repo.send(conversationId, body);
    if (ref.mounted) _add(message);
    return message;
  }

  /// A message pushed over the socket.
  void onLive(Message message) => _add(message);

  /// The other person read the caller's messages sent up to [readAt].
  void onRead(DateTime readAt) {
    final current = state.value;
    if (state.isLoading || current == null) {
      final pending = _pendingRead;
      if (pending == null || readAt.isAfter(pending)) _pendingRead = readAt;
      return;
    }
    state = AsyncData(
      current.copyWith(messages: _readUpTo(current.messages, readAt)),
    );
  }

  /// Marks the other person's messages read, then refreshes the badge and
  /// the list.
  Future<void> markRead() async {
    await _repo.markRead(conversationId);
    if (!ref.mounted) return;
    ref.invalidate(unreadMessageCountProvider);
    ref.invalidate(conversationsProvider);
  }

  void _add(Message message) {
    final current = state.value;
    // (Re)loading: the page being fetched may not contain it yet.
    if (state.isLoading || current == null) {
      _pendingLive.add(message);
      return;
    }
    final messages = _merged(current.messages, message);
    if (identical(messages, current.messages)) return;
    state = AsyncData(current.copyWith(messages: messages));
  }

  /// [messages] plus [message] in `(sentAt, id)` order; the same list when
  /// the id is already there.
  static List<Message> _merged(List<Message> messages, Message message) {
    if (messages.any((m) => m.id == message.id)) return messages;
    final result = [...messages, message];
    if (result.length > 1 && _compare(result[result.length - 2], message) > 0) {
      result.sort(_compare);
    }
    return result;
  }

  static List<Message> _readUpTo(List<Message> messages, DateTime readAt) => [
    for (final m in messages)
      m.mine && m.readAt == null && !m.sentAt.isAfter(readAt)
          ? m.copyWith(readAt: readAt)
          : m,
  ];

  static int _compare(Message a, Message b) {
    final bySent = a.sentAt.compareTo(b.sentAt);
    return bySent != 0 ? bySent : a.id.compareTo(b.id);
  }
}

final threadProvider = AsyncNotifierProvider.autoDispose
    .family<ThreadController, ThreadState, String>(
      ThreadController.new,
      retry: (_, _) => null,
    );

/// Conversation ids whose thread is on screen. The thread view adds its id
/// on mount and removes it on dispose; live messages for these are appended
/// (and marked read) instead of refreshing the list. Mounts are counted per
/// id, so a view remounted in the same frame (its add queued before the old
/// view's remove) keeps the id open.
class OpenThreads extends Notifier<Set<String>> {
  final _mounts = <String, int>{};

  @override
  Set<String> build() {
    _mounts.clear();
    return const {};
  }

  void add(String conversationId) {
    _mounts.update(conversationId, (n) => n + 1, ifAbsent: () => 1);
    if (!state.contains(conversationId)) state = {...state, conversationId};
  }

  /// Safe after the container is gone (the view removes its id after
  /// dispose).
  void remove(String conversationId) {
    if (!ref.mounted) return;
    final n = _mounts[conversationId];
    if (n == null) return;
    if (n > 1) {
      _mounts[conversationId] = n - 1;
      return;
    }
    _mounts.remove(conversationId);
    state = {...state}..remove(conversationId);
  }
}

final openThreadsProvider = NotifierProvider<OpenThreads, Set<String>>(
  OpenThreads.new,
);
