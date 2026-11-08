// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_workout_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientWorkoutResponse _$ClientWorkoutResponseFromJson(
  Map<String, dynamic> json,
) => _ClientWorkoutResponse(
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
  description: json['description'] as String?,
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  clientNotes: json['clientNotes'] as String?,
  canAct: json['canAct'] as bool,
  exercises: (json['exercises'] as List<dynamic>)
      .map(
        (e) =>
            ClientWorkoutExerciseResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$ClientWorkoutResponseToJson(
  _ClientWorkoutResponse instance,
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
  'description': instance.description,
  'startedAt': instance.startedAt?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'clientNotes': instance.clientNotes,
  'canAct': instance.canAct,
  'exercises': instance.exercises.map((e) => e.toJson()).toList(),
};
