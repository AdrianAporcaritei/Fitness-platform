// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_workout_exercise_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientWorkoutExerciseResponse _$ClientWorkoutExerciseResponseFromJson(
  Map<String, dynamic> json,
) => _ClientWorkoutExerciseResponse(
  id: json['id'] as String,
  exerciseId: json['exerciseId'] as String,
  exerciseName: json['exerciseName'] as String,
  position: (json['position'] as num).toInt(),
  supersetGroup: (json['supersetGroup'] as num?)?.toInt(),
  restSeconds: (json['restSeconds'] as num?)?.toInt(),
  coachNotes: json['coachNotes'] as String?,
  lastTime: json['lastTime'] == null
      ? null
      : LastTime.fromJson(json['lastTime'] as Map<String, dynamic>),
  sets: (json['sets'] as List<dynamic>)
      .map((e) => ClientWorkoutSetResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ClientWorkoutExerciseResponseToJson(
  _ClientWorkoutExerciseResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'exerciseId': instance.exerciseId,
  'exerciseName': instance.exerciseName,
  'position': instance.position,
  'supersetGroup': instance.supersetGroup,
  'restSeconds': instance.restSeconds,
  'coachNotes': instance.coachNotes,
  'lastTime': instance.lastTime?.toJson(),
  'sets': instance.sets.map((e) => e.toJson()).toList(),
};
