import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../messages/chat_socket.dart';
import 'notifications_repository.dart';

/// Routes the live notification events into the notification providers. The
/// socket itself is connected by `ChatSession`. Kept alive by the shells
/// (`ref.watch(notificationSessionProvider)`).
class NotificationSession {
  NotificationSession(this._ref) {
    final socket = _ref.read(chatSocketProvider);
    _subscriptions = [
      socket.connection.listen(_onConnection),
      socket.notificationEvents.listen(_onEvent),
    ];
  }

  final Ref _ref;
  late final List<StreamSubscription<Object?>> _subscriptions;
  ChatConnection _connection = ChatConnection.disconnected;

  void _onConnection(ChatConnection state) {
    final previous = _connection;
    _connection = state;
    if (state != ChatConnection.connected ||
        previous == ChatConnection.connected) {
      return;
    }
    // Events may have been missed while the socket was down.
    _ref.invalidate(unreadNotificationCountProvider);
    _ref.invalidate(notificationListProvider);
  }

  void _onEvent(NotificationEvent event) {
    _ref.read(unreadNotificationCountProvider.notifier).set(event.unreadCount);
    // A list that is not on screen is left alone: a push never loads it.
    if (!_ref.exists(notificationListProvider)) return;
    final list = _ref.read(notificationListProvider.notifier);
    switch (event) {
      case NotificationCreatedEvent(:final notification):
        list.onLive(notification);
      case NotificationsReadEvent(:final unreadCount):
        list.onRead(unreadCount);
    }
  }

  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
  }
}

final notificationSessionProvider = Provider<NotificationSession>((ref) {
  final session = NotificationSession(ref);
  ref.onDispose(session.dispose);
  return session;
});
