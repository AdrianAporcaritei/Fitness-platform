import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../../core/api/generated/export.dart';
import '../../core/config.dart';

enum ChatConnection { disconnected, connecting, connected }

/// A live update pushed on `/user/queue/chat`.
sealed class ChatEvent {
  const ChatEvent(this.conversationId);

  final String conversationId;
}

/// A new message in [conversationId] (also the caller's own, from any tab).
final class ChatMessageEvent extends ChatEvent {
  const ChatMessageEvent(super.conversationId, this.message);

  final Message message;
}

/// The other person read the caller's messages sent up to [readAt].
final class ChatReadEvent extends ChatEvent {
  const ChatReadEvent(super.conversationId, this.readAt);

  final DateTime readAt;
}

/// The client of [conversationId] deleted their account: the conversation is
/// gone (only the coach gets this).
final class ChatConversationDeletedEvent extends ChatEvent {
  const ChatConversationDeletedEvent(super.conversationId);
}

/// A live update pushed on `/user/queue/notifications`.
sealed class NotificationEvent {
  const NotificationEvent(this.unreadCount);

  /// The caller's unread notifications after this change.
  final int unreadCount;
}

/// A new notification, or a grouped one that surfaced again (same id).
final class NotificationCreatedEvent extends NotificationEvent {
  const NotificationCreatedEvent(this.notification, int unreadCount)
    : super(unreadCount);

  final AppNotification notification;
}

/// Notifications were marked read (in any session of the caller).
final class NotificationsReadEvent extends NotificationEvent {
  const NotificationsReadEvent(super.unreadCount);
}

/// The receive-only live connection (chat and notifications). Everything
/// still works without it (REST); it only makes changes appear live.
abstract interface class ChatSocket {
  Stream<ChatEvent> get events;

  Stream<NotificationEvent> get notificationEvents;

  Stream<ChatConnection> get connection;

  /// Connects and keeps reconnecting until [disconnect]. [token] is called
  /// before every attempt, so a reconnect uses a fresh access token; `null`
  /// stops trying.
  Future<void> connect(Future<String?> Function() token);

  Future<void> disconnect();
}

/// `ws(s)://<host:port of [apiBaseUrl]>/ws`.
String stompUrlFor(String apiBaseUrl) {
  final api = Uri.parse(apiBaseUrl);
  return Uri(
    scheme: api.scheme == 'https' ? 'wss' : 'ws',
    host: api.host,
    port: api.hasPort ? api.port : null,
    path: '/ws',
  ).toString();
}

/// Parses a `/user/queue/chat` body; `null` for unknown types or bad JSON.
ChatEvent? parseChatEvent(String? body) {
  if (body == null) return null;
  try {
    final json = jsonDecode(body) as Map<String, Object?>;
    final conversationId = json['conversationId'] as String;
    switch (json['type']) {
      case 'MESSAGE':
        return ChatMessageEvent(
          conversationId,
          Message.fromJson(json['message'] as Map<String, Object?>),
        );
      case 'READ':
        return ChatReadEvent(
          conversationId,
          DateTime.parse(json['readAt'] as String),
        );
      case 'CONVERSATION_DELETED':
        return ChatConversationDeletedEvent(conversationId);
    }
  } catch (_) {
    // Malformed frame: ignore it, the next reload catches up.
  }
  return null;
}

/// Parses a `/user/queue/notifications` body; `null` for unknown types or
/// bad JSON.
NotificationEvent? parseNotificationEvent(String? body) {
  if (body == null) return null;
  try {
    final json = jsonDecode(body) as Map<String, Object?>;
    switch (json['type']) {
      case 'NOTIFICATION_CREATED':
        return NotificationCreatedEvent(
          AppNotification.fromJson(
            json['notification'] as Map<String, Object?>,
          ),
          json['unreadCount'] as int,
        );
      case 'NOTIFICATIONS_READ':
        return NotificationsReadEvent(json['unreadCount'] as int);
    }
  } catch (_) {
    // Malformed frame: ignore it, the next reload catches up.
  }
  return null;
}

/// STOMP over a plain WebSocket. The server sends no heartbeats, so none are
/// negotiated; a dropped or server-closed session (bad or expired token)
/// reconnects after 1, 2, 5, 10, 30 s, then every 30 s, each attempt with a
/// freshly fetched token.
class StompChatSocket implements ChatSocket {
  StompChatSocket({String? url}) : url = url ?? stompUrlFor(apiBaseUrl);

  static const backoff = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];
  static const destination = '/user/queue/chat';
  static const notificationsDestination = '/user/queue/notifications';

  final String url;

  final _events = StreamController<ChatEvent>.broadcast();
  final _notificationEvents = StreamController<NotificationEvent>.broadcast();
  final _connection = StreamController<ChatConnection>.broadcast();

  Future<String?> Function()? _token;
  StompClient? _client;
  Timer? _retry;
  ChatConnection _state = ChatConnection.disconnected;

  /// Bumped by every attempt and by [disconnect]: callbacks of an older
  /// attempt are ignored.
  int _attempt = 0;
  int _failures = 0;

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  Stream<NotificationEvent> get notificationEvents =>
      _notificationEvents.stream;

  @override
  Stream<ChatConnection> get connection => _connection.stream;

  @override
  Future<void> connect(Future<String?> Function() token) async {
    final active = _token != null;
    _token = token;
    if (active) return;
    _failures = 0;
    await _open();
  }

  @override
  Future<void> disconnect() async {
    _token = null;
    _stop();
    _set(ChatConnection.disconnected);
  }

  Future<void> dispose() async {
    await disconnect();
    await _events.close();
    await _notificationEvents.close();
    await _connection.close();
  }

  void _stop() {
    _attempt++;
    _retry?.cancel();
    _retry = null;
    _client?.deactivate();
    _client = null;
  }

  Future<void> _open() async {
    final tokenSource = _token;
    if (tokenSource == null) return;
    final attempt = ++_attempt;
    _set(ChatConnection.connecting);
    String? token;
    try {
      token = await tokenSource();
    } catch (_) {
      // Network failure while refreshing: try again later.
      if (attempt == _attempt) _lost(attempt);
      return;
    }
    if (attempt != _attempt || _token == null) return;
    if (token == null) {
      // Signed out meanwhile; the session calls disconnect.
      _token = null;
      _set(ChatConnection.disconnected);
      return;
    }

    late final StompClient client;
    client = StompClient(
      config: StompConfig(
        url: url,
        reconnectDelay: Duration.zero, // reconnects are ours (fresh token)
        heartbeatIncoming: Duration.zero,
        heartbeatOutgoing: Duration.zero,
        connectionTimeout: const Duration(seconds: 10),
        stompConnectHeaders: {'Authorization': 'Bearer $token'},
        onConnect: (_) {
          if (attempt != _attempt) return;
          _failures = 0;
          client.subscribe(
            destination: destination,
            callback: (frame) {
              if (attempt != _attempt) return;
              final event = parseChatEvent(frame.body);
              if (event != null) _events.add(event);
            },
          );
          client.subscribe(
            destination: notificationsDestination,
            callback: (frame) {
              if (attempt != _attempt) return;
              final event = parseNotificationEvent(frame.body);
              if (event != null) _notificationEvents.add(event);
            },
          );
          _set(ChatConnection.connected);
        },
        onStompError: (_) => _lost(attempt),
        onWebSocketError: (_) => _lost(attempt),
        onWebSocketDone: () => _lost(attempt),
      ),
    );
    _client = client;
    client.activate();
  }

  /// The attempt failed or the session closed: schedule the next one.
  void _lost(int attempt) {
    if (attempt != _attempt || _token == null) return;
    _stop();
    _set(ChatConnection.disconnected);
    final delay = backoff[_failures.clamp(0, backoff.length - 1)];
    _failures++;
    _retry = Timer(delay, () {
      _retry = null;
      _open();
    });
  }

  void _set(ChatConnection state) {
    if (state == _state) return;
    _state = state;
    if (!_connection.isClosed) _connection.add(state);
  }
}

final chatSocketProvider = Provider<ChatSocket>((ref) {
  final socket = StompChatSocket();
  ref.onDispose(socket.dispose);
  return socket;
});
