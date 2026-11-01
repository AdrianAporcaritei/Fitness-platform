// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_workout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookWorkoutRequest _$BookWorkoutRequestFromJson(Map<String, dynamic> json) =>
    _BookWorkoutRequest(
      clientId: json['clientId'] as String,
      workoutId: json['workoutId'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: json['startTime'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
    );

Map<String, dynamic> _$BookWorkoutRequestToJson(_BookWorkoutRequest instance) =>
    <String, dynamic>{
      'clientId': instance.clientId,
      'workoutId': instance.workoutId,
      'date': instance.date.toIso8601String(),
      'startTime': instance.startTime,
      'durationMinutes': instance.durationMinutes,
    };
