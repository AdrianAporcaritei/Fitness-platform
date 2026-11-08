// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_workout_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientWorkoutSummary _$ClientWorkoutSummaryFromJson(
  Map<String, dynamic> json,
) => _ClientWorkoutSummary(
  id: json['id'] as String,
  name: json['name'] as String,
  scheduledDate: DateTime.parse(json['scheduledDate'] as String),
  startTime: json['startTime'] as String?,
  durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
  status: WorkoutStatus.fromJson(json['status'] as String),
  missed: json['missed'] as bool,
  planName: json['planName'] as String?,
  exerciseCount: (json['exerciseCount'] as num).toInt(),
  setCount: (json['setCount'] as num).toInt(),
  doneSetCount: (json['doneSetCount'] as num).toInt(),
  perceivedExertion: (json['perceivedExertion'] as num?)?.toInt(),
  rating: (json['rating'] as num?)?.toInt(),
);

Map<String, dynamic> _$ClientWorkoutSummaryToJson(
  _ClientWorkoutSummary instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'scheduledDate': instance.scheduledDate.toIso8601String(),
  'startTime': instance.startTime,
  'durationMinutes': instance.durationMinutes,
  'status': instance.status.toJson(),
  'missed': instance.missed,
  'planName': instance.planName,
  'exerciseCount': instance.exerciseCount,
  'setCount': instance.setCount,
  'doneSetCount': instance.doneSetCount,
  'perceivedExertion': instance.perceivedExertion,
  'rating': instance.rating,
};
