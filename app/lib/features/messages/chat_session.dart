import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/routing/router.dart';
import 'chat_socket.dart';
import 'messages_repository.dart';

/// Connects the chat socket while a coach or client is signed in and routes
/// its events into the message providers. Kept alive by the shells
/// (`ref.watch(chatSessionProvider)`).
class ChatSession {
  ChatSession(this._ref) {
    _socket = _ref.read(chatSocketProvider);
    final binding = WidgetsBinding.instance;
    _visible = _isVisible(binding.lifecycleState);
    _lifecycle = AppLifecycleListener(
      binding: binding,
      onStateChange: _onLifecycle,
    );
    _subscriptions = [
      _socket.connection.listen(_onConnection),
      _socket.events.listen(_onEvent),
    ];
    _ref.listen<AuthState>(
      authControllerProvider,
      (_, next) => _onAuth(next),
      fireImmediately: true,
    );
  }

  final Ref _ref;
  late final ChatSocket _socket;
  late final AppLifecycleListener _lifecycle;
  late final List<StreamSubscription<Object?>> _subscriptions;

  /// The user the socket is connected for, if any.
  String? _userId;
  ChatConnection _connection = ChatConnection.disconnected;
  bool _visible = true;

  /// Open threads with a live message whose read waits for visibility.
  final _deferredReads = <String>{};

  void _onAuth(AuthState auth) {
    final user = auth is SignedIn ? auth.user : null;
    final chatUser =
        user != null &&
            !user.consentRequired &&
            (user.role == UserResponseRole.coach ||
                user.role == UserResponseRole.client)
        ? user.id
        : null;
    if (chatUser == _userId) return;
    if (_userId != null) unawaited(_socket.disconnect());
    _userId = chatUser;
    if (chatUser != null) {
      unawaited(
        _socket.connect(
          () => _ref.read(authControllerProvider.notifier).validAccessToken(),
        ),
      );
    }
  }

  void _onConnection(ChatConnection state) {
    final previous = _connection;
    _connection = state;
    _ref.read(chatConnectionProvider.notifier).set(state);
    if (state != ChatConnection.connected ||
        previous == ChatConnection.connected) {
      return;
    }
    // Messages may have arrived while the socket was down.
    _ref.invalidate(conversationsProvider);
    _ref.invalidate(unreadMessageCountProvider);
    _ref.invalidate(threadProvider);
  }

  void _onEvent(ChatEvent event) {
    final open = _ref.read(openThreadsProvider).contains(event.conversationId);
    switch (event) {
      case ChatMessageEvent(:final conversationId, :final message):
        if (!open) {
          _refreshList();
          return;
        }
        _ref.read(threadProvider(conversationId).notifier).onLive(message);
        if (!message.mine && _visible) {
          // Refreshes the list and the badge once it is done.
          _markRead(conversationId);
          return;
        }
        if (!message.mine) _deferredReads.add(conversationId);
        // The list preview and order follow the new message.
        _ref.invalidate(conversationsProvider);
      case ChatReadEvent(:final conversationId, :final readAt):
        if (!open) {
          _refreshList();
          return;
        }
        _ref.read(threadProvider(conversationId).notifier).onRead(readAt);
      case ChatConversationDeletedEvent(:final conversationId):
        _refreshList();
        _ref.invalidate(threadProvider(conversationId));
        _leave(conversationId);
    }
  }

  /// Back to the list if [conversationId] is the one on screen.
  void _leave(String conversationId) {
    final router = _ref.read(routerProvider);
    final location = router.routerDelegate.currentConfiguration.uri.toString();
    if (location == Routes.coachMessage(conversationId) ||
        location == Routes.coachMessagesSelected(conversationId)) {
      router.go(Routes.coachMessages);
    }
  }

  void _onLifecycle(AppLifecycleState state) {
    final wasVisible = _visible;
    _visible = _isVisible(state);
    if (!_visible || wasVisible) return;
    final open = _ref.read(openThreadsProvider);
    final deferred = _deferredReads.where(open.contains).toList();
    _deferredReads.clear();
    for (final id in deferred) {
      _markRead(id);
    }
  }

  void _refreshList() {
    _ref.invalidate(conversationsProvider);
    _ref.invalidate(unreadMessageCountProvider);
  }

  void _markRead(String conversationId) {
    unawaited(
      _ref.read(threadProvider(conversationId).notifier).markRead().catchError((
        Object _,
      ) {
        // Best effort: the next open or reload marks it again.
      }),
    );
  }

  /// `inactive` stays visible: Flutter web maps a window blur to it.
  static bool _isVisible(AppLifecycleState? state) => switch (state) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
    _ => true,
  };

  void dispose() {
    _lifecycle.dispose();
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    if (_userId != null) unawaited(_socket.disconnect());
  }
}

final chatSessionProvider = Provider<ChatSession>((ref) {
  final session = ChatSession(ref);
  ref.onDispose(session.dispose);
  return session;
});

/// The socket's current state (e.g. for a "Reconnecting…" line), kept by
/// [ChatSession].
class ChatConnectionState extends Notifier<ChatConnection> {
  @override
  ChatConnection build() => ChatConnection.disconnected;

  void set(ChatConnection value) => state = value;
}

final chatConnectionProvider =
    NotifierProvider<ChatConnectionState, ChatConnection>(
      ChatConnectionState.new,
    );
