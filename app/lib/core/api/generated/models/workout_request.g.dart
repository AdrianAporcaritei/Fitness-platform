// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutRequest _$WorkoutRequestFromJson(Map<String, dynamic> json) =>
    _WorkoutRequest(
      name: json['name'] as String,
      exercises: (json['exercises'] as List<dynamic>)
          .map(
            (e) => WorkoutExerciseRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$WorkoutRequestToJson(_WorkoutRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
      'description': instance.description,
    };
