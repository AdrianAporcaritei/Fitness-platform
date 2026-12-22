import 'dart:async';

import 'package:ana_fit_lab/core/api/generated/export.dart'
    hide UnreadNotificationCount;
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/features/notifications/notifications_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeApi api;
  late ProviderContainer container;
  late List<Map<String, Object?>> server;
  late ProviderSubscription<Object?> listSubscription;

  setUp(() async {
    api = FakeApi();
    server = [for (var i = 0; i < 25; i++) notificationJson(id: 'n$i')];
    api.on('GET', '/notifications', (r) {
      return FakeResponse.json(
        200,
        notificationPageJson(
          server,
          page: r.queryParameters['page'] as int,
          size: r.queryParameters['size'] as int,
        ),
      );
    });
    container = await makeContainer(api: api);
    await container
        .read(authControllerProvider.notifier)
        .applySession(
          TokenResponse.fromJson(
            tokenJson(
              user: userJson(role: 'CLIENT'),
              now: testNow,
            ),
          ),
        );
    listSubscription = container.listen(notificationListProvider, (_, _) {});
    await container.read(notificationListProvider.future);
  });

  NotificationListState list() =>
      container.read(notificationListProvider).requireValue;

  NotificationList controller() =>
      container.read(notificationListProvider.notifier);

  List<String> ids() => [for (final n in list().items) n.id];

  test('loads first page and loadMore appends', () async {
    expect(ids(), [for (var i = 0; i < 20; i++) 'n$i']);
    expect(list().hasMore, isTrue);

    await controller().loadMore();

    expect(ids(), [for (var i = 0; i < 25; i++) 'n$i']);
    expect(list().hasMore, isFalse);

    await controller().loadMore();
    expect(api.count('GET', '/notifications'), 2);
  });

  test('loadMore after live arrivals neither skips nor repeats', () async {
    for (var i = 0; i < 25; i++) {
      final live = notificationJson(id: 'live$i');
      server.insert(0, live);
      controller().onLive(AppNotification.fromJson(live));
    }

    while (list().hasMore) {
      await controller().loadMore();
    }

    expect(ids(), [for (final n in server) n['id']]);
  });

  test('markRead sets readAt locally', () async {
    api.on('POST', '/notifications/n1/read', (_) => FakeResponse.empty(204));

    await controller().markRead('n1');

    expect(api.count('POST', '/notifications/n1/read'), 1);
    expect(list().items[1].readAt, testNow);
    expect(list().items[0].readAt, isNull);
    expect(api.count('GET', '/notifications'), 1);
  });

  test('failed markRead leaves the row unread', () async {
    api.on(
      'POST',
      '/notifications/n1/read',
      (_) => FakeResponse.problem(404, 'NOTIFICATION_NOT_FOUND'),
    );

    await expectLater(controller().markRead('n1'), throwsA(anything));

    expect(list().items[1].readAt, isNull);
  });

  test('markAllRead marks every loaded item', () async {
    api.on('POST', '/notifications/read-all', (_) => FakeResponse.empty(204));
    await controller().loadMore();

    await controller().markAllRead();

    expect(api.count('POST', '/notifications/read-all'), 1);
    expect(list().items, hasLength(25));
    expect(list().items.every((n) => n.readAt == testNow), isTrue);
  });

  group('badge without a socket push', () {
    late int unread;

    setUp(() async {
      unread = 3;
      api.on(
        'GET',
        '/notifications/unread-count',
        (_) => FakeResponse.json(200, {'count': unread}),
      );
      container.listen(unreadNotificationCountProvider, (_, _) {});
      expect(await container.read(unreadNotificationCountProvider.future), 3);
    });

    /// Answers [path] with 204 after the server's count became [after].
    void onRead(String path, int after) => api.on('POST', path, (_) {
      unread = after;
      return FakeResponse.empty(204);
    });

    test('markRead re-reads the unread count', () async {
      onRead('/notifications/n1/read', 2);

      await controller().markRead('n1');

      expect(await container.read(unreadNotificationCountProvider.future), 2);
    });

    test('markAllRead re-reads the unread count', () async {
      onRead('/notifications/read-all', 0);

      await controller().markAllRead();

      expect(await container.read(unreadNotificationCountProvider.future), 0);
    });

    // A tap marks the row read and leaves the page at once.
    test('the count is re-read when the list is left mid-request', () async {
      final response = Completer<FakeResponse>();
      api.on('POST', '/notifications/n1/read', (_) => response.future);
      // Only the page's own subscription keeps the list alive.
      listSubscription.close();
      final page = container.listen(notificationListProvider, (_, _) {});
      final request = container
          .read(notificationListProvider.notifier)
          .markRead('n1');
      page.close();
      await pumpEventQueue();

      unread = 2;
      response.complete(FakeResponse.empty(204));
      await request;

      expect(await container.read(unreadNotificationCountProvider.future), 2);
    });
  });
}
