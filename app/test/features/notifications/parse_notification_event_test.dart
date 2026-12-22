import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  test('NOTIFICATION_CREATED parses notification and count', () {
    final event = parseNotificationEvent(
      jsonEncode({
        'type': 'NOTIFICATION_CREATED',
        'notification': notificationJson(
          id: 'n7',
          createdAt: '2026-01-15T10:00:00.123456Z',
        ),
        'unreadCount': 3,
      }),
    );
    expect(event, isA<NotificationCreatedEvent>());
    event as NotificationCreatedEvent;
    expect(event.unreadCount, 3);
    expect(event.notification.id, 'n7');
    expect(event.notification.type, NotificationType.workoutCompleted);
    expect(event.notification.payload.workoutName, 'Legs');
    expect(event.notification.relatedUser.firstName, 'Ion');
    expect(
      event.notification.createdAt,
      DateTime.utc(2026, 1, 15, 10, 0, 0, 123, 456),
    );
    expect(event.notification.readAt, isNull);
  });

  test('NOTIFICATIONS_READ parses count', () {
    final event = parseNotificationEvent(
      '{"type":"NOTIFICATIONS_READ","unreadCount":2}',
    );
    expect(event, isA<NotificationsReadEvent>());
    expect((event! as NotificationsReadEvent).unreadCount, 2);
  });

  test('unknown type and bad JSON give null', () {
    expect(parseNotificationEvent('{"type":"PROBE","unreadCount":1}'), isNull);
    expect(parseNotificationEvent('not json'), isNull);
    expect(parseNotificationEvent('[1, 2]'), isNull);
    expect(parseNotificationEvent(null), isNull);
    // Created without its notification, read without its count.
    expect(
      parseNotificationEvent('{"type":"NOTIFICATION_CREATED","unreadCount":1}'),
      isNull,
    );
    expect(parseNotificationEvent('{"type":"NOTIFICATIONS_READ"}'), isNull);
  });
}
