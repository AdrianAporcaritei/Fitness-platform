// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_related_user.freezed.dart';
part 'notification_related_user.g.dart';

/// The other party, the client for a coach and the coach for a client.
@Freezed()
abstract class NotificationRelatedUser with _$NotificationRelatedUser {
  const factory NotificationRelatedUser({
    required String id,
    required String firstName,
    required String lastName,
  }) = _NotificationRelatedUser;
  
  factory NotificationRelatedUser.fromJson(Map<String, Object?> json) => _$NotificationRelatedUserFromJson(json);
}
