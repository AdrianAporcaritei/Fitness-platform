// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExerciseRequest _$ExerciseRequestFromJson(Map<String, dynamic> json) =>
    _ExerciseRequest(
      name: json['name'] as String,
      primaryMuscleGroup: MuscleGroup.fromJson(
        json['primaryMuscleGroup'] as String,
      ),
      secondaryMuscleGroups: (json['secondaryMuscleGroups'] as List<dynamic>?)
          ?.map((e) => MuscleGroup.fromJson(e as String))
          .toList(),
      equipment: json['equipment'] == null
          ? null
          : Equipment.fromJson(json['equipment'] as String),
      instructions: json['instructions'] as String?,
    );

Map<String, dynamic> _$ExerciseRequestToJson(_ExerciseRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'primaryMuscleGroup': instance.primaryMuscleGroup.toJson(),
      'secondaryMuscleGroups': instance.secondaryMuscleGroups
          ?.map((e) => e.toJson())
          .toList(),
      'equipment': instance.equipment?.toJson(),
      'instructions': instance.instructions,
    };
