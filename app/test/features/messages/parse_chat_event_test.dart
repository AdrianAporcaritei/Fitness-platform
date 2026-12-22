import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:flutter_test/flutter_test.dart';

// The STOMP bodies as the backend pushes them (ChatSocketTest), with the
// microsecond instants PostgreSQL timestamps carry.
const _conv = '0b6f3c1e-1d2a-4f7b-9a51-3c2e7d8f9a10';
const _message =
    '{"type":"MESSAGE","conversationId":"$_conv","message":{'
    '"id":"5a1c2b3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d",'
    '"senderId":"7c8d9e0f-1a2b-4c3d-8e4f-5a6b7c8d9e0f",'
    '"mine":false,"body":"Hello",'
    '"sentAt":"2026-01-15T10:00:00.123456Z","readAt":null}}';
const _read =
    '{"type":"READ","conversationId":"$_conv",'
    '"readAt":"2026-01-15T10:01:00.654321Z"}';

void main() {
  test('message', () {
    final event = parseChatEvent(_message);
    expect(event, isA<ChatMessageEvent>());
    event as ChatMessageEvent;
    expect(event.conversationId, _conv);
    final m = event.message;
    expect(m.id, '5a1c2b3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d');
    expect(m.senderId, '7c8d9e0f-1a2b-4c3d-8e4f-5a6b7c8d9e0f');
    expect(m.mine, isFalse);
    expect(m.body, 'Hello');
    expect(m.sentAt, DateTime.utc(2026, 1, 15, 10, 0, 0, 123, 456));
    expect(m.sentAt.isUtc, isTrue);
    expect(m.readAt, isNull);
  });

  test('read', () {
    final event = parseChatEvent(_read);
    expect(event, isA<ChatReadEvent>());
    event as ChatReadEvent;
    expect(event.conversationId, _conv);
    expect(event.readAt, DateTime.utc(2026, 1, 15, 10, 1, 0, 654, 321));
  });

  test('conversationDeleted', () {
    final event = parseChatEvent(
      '{"type":"CONVERSATION_DELETED","conversationId":"c1"}',
    );
    expect(event, isA<ChatConversationDeletedEvent>());
    expect(event!.conversationId, 'c1');
  });

  test('unknownTypeIgnored', () {
    expect(
      parseChatEvent('{"type":"PROBE","conversationId":"$_conv"}'),
      isNull,
    );
    expect(parseChatEvent('{"type":"PROBE"}'), isNull);
  });

  test('badJsonIgnored', () {
    expect(parseChatEvent('not json'), isNull);
    expect(parseChatEvent('[1, 2]'), isNull);
    expect(parseChatEvent(null), isNull);
    // A MESSAGE without its message.
    expect(
      parseChatEvent('{"type":"MESSAGE","conversationId":"$_conv"}'),
      isNull,
    );
  });

  test('missingConversationIdIgnored', () {
    expect(
      parseChatEvent(_message.replaceFirst('"conversationId":"$_conv",', '')),
      isNull,
    );
    expect(
      parseChatEvent(_read.replaceFirst('"conversationId":"$_conv",', '')),
      isNull,
    );
  });
}
