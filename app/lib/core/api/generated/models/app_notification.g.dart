// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    _AppNotification(
      id: json['id'] as String,
      type: NotificationType.fromJson(json['type'] as String),
      payload: NotificationPayload.fromJson(
        json['payload'] as Map<String, dynamic>,
      ),
      relatedUser: NotificationRelatedUser.fromJson(
        json['relatedUser'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      available: json['available'] as bool,
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String),
    );

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type.toJson(),
      'payload': instance.payload.toJson(),
      'relatedUser': instance.relatedUser.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'available': instance.available,
      'readAt': instance.readAt?.toIso8601String(),
    };
