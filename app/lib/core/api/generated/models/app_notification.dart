// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'notification_payload.dart';
import 'notification_related_user.dart';
import 'notification_type.dart';

part 'app_notification.freezed.dart';
part 'app_notification.g.dart';

@Freezed()
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required NotificationType type,
    required NotificationPayload payload,
    required NotificationRelatedUser relatedUser,
    required DateTime createdAt,

    /// False when the target was deleted or the caller no longer has access to it.
    required bool available,

    /// Null while unread.
    DateTime? readAt,
  }) = _AppNotification;
  
  factory AppNotification.fromJson(Map<String, Object?> json) => _$AppNotificationFromJson(json);
}
