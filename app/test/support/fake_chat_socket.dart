import 'dart:async';

import 'package:ana_fit_lab/features/messages/chat_socket.dart';

/// In-memory [ChatSocket]: tests push events and connection states by hand.
/// Never opens a network connection.
class FakeChatSocket implements ChatSocket {
  final _events = StreamController<ChatEvent>.broadcast();
  final _notificationEvents = StreamController<NotificationEvent>.broadcast();
  final _connection = StreamController<ChatConnection>.broadcast();

  int connectCalls = 0;
  int disconnectCalls = 0;

  /// The token source passed to the latest [connect].
  Future<String?> Function()? tokenSource;

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  Stream<NotificationEvent> get notificationEvents =>
      _notificationEvents.stream;

  @override
  Stream<ChatConnection> get connection => _connection.stream;

  @override
  Future<void> connect(Future<String?> Function() token) async {
    connectCalls++;
    tokenSource = token;
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    tokenSource = null;
  }

  void emit(ChatEvent event) => _events.add(event);

  void emitNotification(NotificationEvent event) =>
      _notificationEvents.add(event);

  void setConnection(ChatConnection state) => _connection.add(state);
}
