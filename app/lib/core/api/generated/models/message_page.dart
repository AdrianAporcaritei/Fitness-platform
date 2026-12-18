// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'message.dart';

part 'message_page.freezed.dart';
part 'message_page.g.dart';

/// Cursor page, newest first. Pass the oldest loaded message id as `before` to load older ones.
@Freezed()
abstract class MessagePage with _$MessagePage {
  const factory MessagePage({
    required List<Message> items,
    required bool hasMore,
  }) = _MessagePage;
  
  factory MessagePage.fromJson(Map<String, Object?> json) => _$MessagePageFromJson(json);
}
