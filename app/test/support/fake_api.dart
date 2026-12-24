import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

typedef FakeHandler = FutureOr<FakeResponse> Function(RequestOptions r);

class FakeResponse {
  FakeResponse._(
    this.status,
    this.body,
    this.contentType, {
    this.headers = const {},
    this.isNetworkError = false,
  });

  factory FakeResponse.json(int status, Object? body) =>
      FakeResponse._(status, jsonEncode(body), 'application/json');

  factory FakeResponse.empty(int status) => FakeResponse._(status, '', null);

  factory FakeResponse.html(int status, String body) =>
      FakeResponse._(status, body, 'text/html');

  factory FakeResponse.problem(
    int status,
    String code, {
    List<Map<String, String>> errors = const [],
    int? retryAfterSeconds,
    String? existingId,
  }) => FakeResponse._(
    status,
    jsonEncode({
      'status': status,
      'code': code,
      'existingId': ?existingId,
      if (errors.isNotEmpty) 'errors': errors,
    }),
    'application/problem+json',
    headers: {
      if (retryAfterSeconds != null) 'retry-after': ['$retryAfterSeconds'],
    },
  );

  factory FakeResponse.networkError() =>
      FakeResponse._(0, '', null, isNetworkError: true);

  final int status;
  final String body;
  final String? contentType;
  final Map<String, List<String>> headers;
  final bool isNetworkError;
}

/// Dio adapter for tests. Paths are matched with the `/api/v1` prefix removed.
class FakeApi implements HttpClientAdapter {
  FakeApi() {
    try {
      addTearDown(verifyNoUnmatched);
    } catch (_) {
      // Constructed outside a test body; callers must verify manually.
    }
    // A client landing on /home loads their own profile for the home card
    // (the fixture user's id); tests that care register their own handler.
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/profile'] = (
      _,
    ) => FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND');
    // ... and the profile page its nutrition targets (none yet).
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/nutrition-targets'] =
        (_) => FakeResponse.json(200, <Object>[]);
    // ... and the client home loads today's workouts (nothing planned).
    _handlers['GET /me/workouts/today'] = (_) => FakeResponse.json(200, {
      'inProgress': null,
      'today': <Object>[],
      'missed': <Object>[],
      'canAct': true,
    });
    // ... and the overview of the client's own id (nothing planned).
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/overview'] = (
      _,
    ) => FakeResponse.json(200, clientOverviewJson(workouts: []));
    // ... and /workouts its (empty) lists.
    for (final list in ['upcoming', 'history']) {
      _handlers['GET /me/workouts/$list'] = (_) => FakeResponse.json(200, {
        'items': <Object>[],
        'page': 0,
        'size': 20,
        'totalItems': 0,
        'totalPages': 0,
      });
    }
    // ... and the client's own reviews card (no reviews yet).
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/weekly-reviews'] =
        (_) => FakeResponse.json(200, weeklyReviewPageJson());
    // ... and the coach feedback card of the client's own diary day (none,
    // for any date: handlers match the path only).
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/nutrition-day-reviews'] =
        (r) => FakeResponse.json(
          200,
          nutritionDayReviewsJson(date: '${r.queryParameters['date']}'),
        );
    // ... and the client's own tasks card (no open tasks), history and, for
    // the "From {coach}" line, their current coach (none).
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/tasks'] = (
      _,
    ) => FakeResponse.json(200, <Object>[]);
    _handlers['GET /clients/11111111-1111-1111-1111-111111111111/tasks/history'] =
        (_) => FakeResponse.json(200, taskPageJson([]));
    _handlers['GET /me/coach'] = (_) => FakeResponse.problem(404, 'NO_COACH');
    // A coach lands on the dashboard (no clients yet); tests that care
    // register their own handler.
    _handlers['GET /coach/dashboard'] = (_) =>
        FakeResponse.json(200, coachDashboardJson());
    // Coaches and clients load their conversations and the unread badge
    // (none yet).
    _handlers['GET /conversations'] = (_) => FakeResponse.json(200, <Object>[]);
    _handlers['GET /conversations/unread-count'] = (_) =>
        FakeResponse.json(200, {'count': 0});
    // ... and their notifications (none yet).
    _handlers['GET /notifications'] = (_) =>
        FakeResponse.json(200, notificationPageJson([]));
    _handlers['GET /notifications/unread-count'] = (_) =>
        FakeResponse.json(200, {'count': 0});
    // An admin's overview asks whether two-factor login is on (it is, so no
    // reminder); tests that care register their own handler.
    _handlers['GET /admin/two-factor'] = (_) =>
        FakeResponse.json(200, twoFactorJson());
  }

  /// Every request that had no handler, e.g. `GET /me`.
  final List<String> unmatched = [];

  final Map<String, FakeHandler> _handlers = {};
  final List<RequestOptions> requests = [];

  static String _key(String method, String path) =>
      '${method.toUpperCase()} $path';

  void on(String method, String path, FakeHandler handler) {
    _handlers[_key(method, path)] = handler;
  }

  int count(String method, String path) {
    final key = _key(method, path);
    return requests
        .where((r) => _key(r.method, _strip(r.uri.path)) == key)
        .length;
  }

  static String _strip(String path) =>
      path.startsWith('/api/v1') ? path.substring('/api/v1'.length) : path;

  /// Fails if any request had no registered handler, even when app code
  /// swallowed the resulting error.
  void verifyNoUnmatched() {
    if (unmatched.isNotEmpty) {
      throw TestFailure('FakeApi: unmatched requests: ${unmatched.join(', ')}');
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = _strip(options.uri.path);
    final handler = _handlers[_key(options.method, path)];
    if (handler == null) {
      unmatched.add(_key(options.method, path));
      throw TestFailure('FakeApi: no handler for ${options.method} $path');
    }

    final timeout = options.receiveTimeout;
    var pending = Future<FakeResponse>.value(handler(options));
    if (timeout != null && timeout > Duration.zero) {
      pending = pending.timeout(
        timeout,
        onTimeout: () => throw DioException.receiveTimeout(
          timeout: timeout,
          requestOptions: options,
        ),
      );
    }
    final res = await pending;

    if (res.isNetworkError) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'FakeApi network error',
      );
    }
    return ResponseBody.fromString(
      res.body,
      res.status,
      headers: {
        ...res.headers,
        if (res.contentType != null) 'content-type': [res.contentType!],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
