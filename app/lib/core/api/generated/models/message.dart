// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

@Freezed()
abstract class Message with _$Message {
  const factory Message({
    required String id,
    required String senderId,

    /// True when the caller sent it.
    required bool mine,
    required String body,
    required DateTime sentAt,

    /// When the other person opened the conversation; null while unread.
    required DateTime? readAt,
  }) = _Message;
  
  factory Message.fromJson(Map<String, Object?> json) => _$MessageFromJson(json);
}
