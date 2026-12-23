// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationPayload _$NotificationPayloadFromJson(Map<String, dynamic> json) =>
    _NotificationPayload(
      kind: json['kind'] == null
          ? null
          : NotificationAssignmentKind.fromJson(json['kind'] as String),
      workoutId: json['workoutId'] as String?,
      workoutName: json['workoutName'] as String?,
      stars: (json['stars'] as num?)?.toInt(),
      planId: json['planId'] as String?,
      planName: json['planName'] as String?,
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      date: json['date'] == null
          ? null
          : DateTime.parse(json['date'] as String),
      weekStart: json['weekStart'] == null
          ? null
          : DateTime.parse(json['weekStart'] as String),
      reviewId: json['reviewId'] as String?,
      taskId: json['taskId'] as String?,
      title: json['title'] as String?,
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
    );

Map<String, dynamic> _$NotificationPayloadToJson(
  _NotificationPayload instance,
) => <String, dynamic>{
  'kind': instance.kind?.toJson(),
  'workoutId': instance.workoutId,
  'workoutName': instance.workoutName,
  'stars': instance.stars,
  'planId': instance.planId,
  'planName': instance.planName,
  'startDate': instance.startDate?.toIso8601String(),
  'date': instance.date?.toIso8601String(),
  'weekStart': instance.weekStart?.toIso8601String(),
  'reviewId': instance.reviewId,
  'taskId': instance.taskId,
  'title': instance.title,
  'dueDate': instance.dueDate?.toIso8601String(),
};
