// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'unread_message_count.freezed.dart';
part 'unread_message_count.g.dart';

@Freezed()
abstract class UnreadMessageCount with _$UnreadMessageCount {
  const factory UnreadMessageCount({
    required int count,
  }) = _UnreadMessageCount;
  
  factory UnreadMessageCount.fromJson(Map<String, Object?> json) => _$UnreadMessageCountFromJson(json);
}
