// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'unread_notification_count.freezed.dart';
part 'unread_notification_count.g.dart';

@Freezed()
abstract class UnreadNotificationCount with _$UnreadNotificationCount {
  const factory UnreadNotificationCount({
    required int count,
  }) = _UnreadNotificationCount;
  
  factory UnreadNotificationCount.fromJson(Map<String, Object?> json) => _$UnreadNotificationCountFromJson(json);
}
