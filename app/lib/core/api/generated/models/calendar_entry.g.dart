// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CalendarEntry _$CalendarEntryFromJson(Map<String, dynamic> json) =>
    _CalendarEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: json['startTime'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      workoutName: json['workoutName'] as String,
      clientId: json['clientId'] as String,
      clientFirstName: json['clientFirstName'] as String,
      clientLastName: json['clientLastName'] as String,
      status: WorkoutStatus.fromJson(json['status'] as String),
      relationshipStatus: CurrentRelationshipStatus.fromJson(
        json['relationshipStatus'] as String,
      ),
      planId: json['planId'] as String?,
      planName: json['planName'] as String?,
      dayIndex: (json['dayIndex'] as num?)?.toInt(),
      missed: json['missed'] as bool,
      rating: (json['rating'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CalendarEntryToJson(_CalendarEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date.toIso8601String(),
      'startTime': instance.startTime,
      'durationMinutes': instance.durationMinutes,
      'workoutName': instance.workoutName,
      'clientId': instance.clientId,
      'clientFirstName': instance.clientFirstName,
      'clientLastName': instance.clientLastName,
      'status': instance.status.toJson(),
      'relationshipStatus': instance.relationshipStatus.toJson(),
      'planId': instance.planId,
      'planName': instance.planName,
      'dayIndex': instance.dayIndex,
      'missed': instance.missed,
      'rating': instance.rating,
    };
