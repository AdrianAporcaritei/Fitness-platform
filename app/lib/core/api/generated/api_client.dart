// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';

import 'openapi/openapi_client.dart';

/// Ana Fit Lab API `v0.1.0`.
///
/// Hand-written contract; each endpoint is added here before it is implemented. Errors follow RFC 9457 (application/problem+json) with a stable machine-readable `code`.
/// Live chat (tag `messages`) uses STOMP over a plain WebSocket at `/ws` (no SockJS). The app sends the access token as an `Authorization: Bearer <access token>` header of the STOMP `CONNECT` frame (never in the URL); a missing, invalid or expired token, or an ADMIN, is rejected, and the server closes the session when the token expires. The only allowed subscriptions are `/user/queue/chat` and `/user/queue/notifications` (see the `notifications` tag); clients never send frames. Chat events are pushed on `/user/queue/chat` after the database commit, only to the two people of the relationship, as JSON. `{"type": "MESSAGE", "conversationId": <uuid>, "message": <Message>}` goes to both people (`mine` is computed per recipient) when a message is sent. `{"type": "READ", "conversationId": <uuid>, "readAt": <date-time>}` goes to the person whose messages were read. `{"type": "CONVERSATION_DELETED", "conversationId": <uuid>}` goes to the coach when their client deletes their account. The REST operations remain the source of truth; the app reloads after every reconnect.
///
class ApiClient {
  ApiClient(
    Dio dio, {
    String? baseUrl,
  })  : _dio = dio,
        _baseUrl = baseUrl;

  final Dio _dio;
  final String? _baseUrl;

  static String get version => '0.1.0';

  OpenapiClient? _openapi;

  OpenapiClient get openapi => _openapi ??= OpenapiClient(_dio, baseUrl: _baseUrl);
}
