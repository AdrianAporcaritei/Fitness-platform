// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'conversation_status.dart';
import 'message_preview.dart';

part 'conversation.freezed.dart';
part 'conversation.g.dart';

/// One coach-client relationship seen as a chat. `id` is the `coach_client` id.
@Freezed()
abstract class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    required String clientId,
    required Author other,
    required ConversationStatus status,
    required DateTime? startedAt,
    required DateTime? endedAt,
    required MessagePreview? lastMessage,
    required int unreadCount,

    /// True while the relationship is ACTIVE or PAUSED.
    required bool canSend,
  }) = _Conversation;
  
  factory Conversation.fromJson(Map<String, Object?> json) => _$ConversationFromJson(json);
}
