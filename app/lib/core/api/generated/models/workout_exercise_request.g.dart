// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_exercise_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutExerciseRequest _$WorkoutExerciseRequestFromJson(
  Map<String, dynamic> json,
) => _WorkoutExerciseRequest(
  exerciseId: json['exerciseId'] as String,
  sets: (json['sets'] as List<dynamic>)
      .map((e) => WorkoutSetRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  supersetGroup: (json['supersetGroup'] as num?)?.toInt(),
  restSeconds: (json['restSeconds'] as num?)?.toInt(),
  coachNotes: json['coachNotes'] as String?,
);

Map<String, dynamic> _$WorkoutExerciseRequestToJson(
  _WorkoutExerciseRequest instance,
) => <String, dynamic>{
  'exerciseId': instance.exerciseId,
  'sets': instance.sets.map((e) => e.toJson()).toList(),
  'supersetGroup': instance.supersetGroup,
  'restSeconds': instance.restSeconds,
  'coachNotes': instance.coachNotes,
};
