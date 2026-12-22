// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'send_message_request.freezed.dart';
part 'send_message_request.g.dart';

@Freezed()
abstract class SendMessageRequest with _$SendMessageRequest {
  const factory SendMessageRequest({
    required String body,
  }) = _SendMessageRequest;
  
  factory SendMessageRequest.fromJson(Map<String, Object?> json) => _$SendMessageRequestFromJson(json);
}
