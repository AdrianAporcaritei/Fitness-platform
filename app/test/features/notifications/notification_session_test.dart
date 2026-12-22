import 'dart:async';

import 'package:ana_fit_lab/core/api/generated/export.dart'
    hide UnreadNotificationCount;
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:ana_fit_lab/features/notifications/notification_session.dart';
import 'package:ana_fit_lab/features/notifications/notifications_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/fixtures.dart';

const _count = '/notifications/unread-count';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeApi api;
  late FakeChatSocket socket;
  late ProviderContainer container;
  var count = 1;

  setUp(() async {
    count = 1;
    api = FakeApi();
    socket = FakeChatSocket();
    api.on('GET', _count, (_) => FakeResponse.json(200, {'count': count}));
    api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
    container = await makeContainer(api: api, chatSocket: socket);
    await container
        .read(authControllerProvider.notifier)
        .applySession(
          TokenResponse.fromJson(
            tokenJson(
              user: userJson(role: 'COACH'),
              now: testNow,
            ),
          ),
        );
    container.listen(notificationSessionProvider, (_, _) {});
  });

  Future<void> watchCount() async {
    container.listen(unreadNotificationCountProvider, (_, _) {});
    await container.read(unreadNotificationCountProvider.future);
  }

  int? unread() => container.read(unreadNotificationCountProvider).value;

  AppNotification notification(String id) =>
      AppNotification.fromJson(notificationJson(id: id));

  List<String> listIds() => container
      .read(notificationListProvider)
      .requireValue
      .items
      .map((n) => n.id)
      .toList();

  Future<List<String>> loadList(List<String> ids) async {
    api.on(
      'GET',
      '/notifications',
      (_) => FakeResponse.json(
        200,
        notificationPageJson([for (final id in ids) notificationJson(id: id)]),
      ),
    );
    container.listen(notificationListProvider, (_, _) {});
    await container.read(notificationListProvider.future);
    return listIds();
  }

  test('created event sets unread count', () async {
    await watchCount();
    expect(unread(), 1);

    socket.emitNotification(NotificationCreatedEvent(notification('n1'), 5));
    await pumpEventQueue();

    expect(unread(), 5);
    // The list is not on screen: the event does not load it.
    expect(api.count('GET', '/notifications'), 0);
  });

  test('read event sets unread count', () async {
    await watchCount();

    socket.emitNotification(const NotificationsReadEvent(0));
    await pumpEventQueue();

    expect(unread(), 0);
    expect(api.count('GET', _count), 1);
  });

  test('event during the first count load is not overwritten', () async {
    final response = Completer<FakeResponse>();
    api.on('GET', _count, (_) => response.future);
    container.listen(unreadNotificationCountProvider, (_, _) {});
    await pumpEventQueue();

    socket.emitNotification(const NotificationsReadEvent(2));
    await pumpEventQueue();
    response.complete(FakeResponse.json(200, {'count': 7}));
    await pumpEventQueue();

    expect(unread(), 2);
  });

  test('reconnect re-reads unread count', () async {
    await watchCount();
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();
    await container.read(unreadNotificationCountProvider.future);
    final before = api.count('GET', _count);

    count = 4;
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();
    expect(api.count('GET', _count), before);

    socket.setConnection(ChatConnection.disconnected);
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();

    expect(unread(), 4);
    expect(api.count('GET', _count), before + 1);
  });

  test('reconnect reloads a loaded list', () async {
    await loadList(['a']);
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();

    expect(api.count('GET', '/notifications'), 2);
  });

  test('created event for loaded id moves row to top', () async {
    expect(await loadList(['a', 'b']), ['a', 'b']);

    socket.emitNotification(NotificationCreatedEvent(notification('b'), 2));
    await pumpEventQueue();

    expect(listIds(), ['b', 'a']);
  });

  test('created event during the first list load is kept', () async {
    final response = Completer<FakeResponse>();
    api.on('GET', '/notifications', (_) => response.future);
    container.listen(notificationListProvider, (_, _) {});
    await pumpEventQueue();

    socket.emitNotification(NotificationCreatedEvent(notification('b'), 2));
    await pumpEventQueue();
    response.complete(
      FakeResponse.json(200, notificationPageJson([notificationJson(id: 'a')])),
    );
    await container.read(notificationListProvider.future);

    expect(listIds(), ['b', 'a']);
  });

  List<bool> listUnread() => container
      .read(notificationListProvider)
      .requireValue
      .items
      .map((n) => n.readAt == null)
      .toList();

  test('read event with count 0 marks the loaded rows read', () async {
    await loadList(['a', 'b']);
    expect(listUnread(), [true, true]);

    socket.emitNotification(const NotificationsReadEvent(0));
    await pumpEventQueue();

    expect(listUnread(), [false, false]);
    // Locally: no request, neither a reload nor a mark-read.
    expect(api.count('GET', '/notifications'), 1);
    expect(api.count('POST', '/notifications/read-all'), 0);
    expect(api.count('POST', '/notifications/a/read'), 0);
  });

  test('read event with unread left reloads a loaded list', () async {
    await loadList(['a', 'b']);

    socket.emitNotification(const NotificationsReadEvent(1));
    await pumpEventQueue();

    expect(api.count('GET', '/notifications'), 2);
  });

  test(
    'read event with count 0 during the first list load refetches',
    () async {
      final stale = Completer<FakeResponse>();
      api.on('GET', '/notifications', (_) => stale.future);
      container.listen(notificationListProvider, (_, _) {});
      await pumpEventQueue();

      api.on(
        'GET',
        '/notifications',
        (_) => FakeResponse.json(
          200,
          notificationPageJson([
            notificationJson(id: 'a', readAt: '2026-10-11T11:00:00Z'),
          ]),
        ),
      );
      socket.emitNotification(const NotificationsReadEvent(0));
      await pumpEventQueue();
      stale.complete(
        FakeResponse.json(
          200,
          notificationPageJson([notificationJson(id: 'a')]),
        ),
      );
      await pumpEventQueue();

      expect(listUnread(), [false]);
    },
  );

  test('read event does not load a list that is not on screen', () async {
    socket.emitNotification(const NotificationsReadEvent(0));
    socket.emitNotification(const NotificationsReadEvent(3));
    await pumpEventQueue();

    expect(api.count('GET', '/notifications'), 0);
  });

  test('sign-out resets the count', () async {
    await watchCount();

    await container.read(authControllerProvider.notifier).logout();
    await pumpEventQueue();

    expect(unread(), 0);
    expect(api.count('GET', _count), 1);
  });
}
