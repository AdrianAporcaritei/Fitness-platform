// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Exercise _$ExerciseFromJson(Map<String, dynamic> json) => _Exercise(
  id: json['id'] as String,
  name: json['name'] as String,
  primaryMuscleGroup: MuscleGroup.fromJson(
    json['primaryMuscleGroup'] as String,
  ),
  secondaryMuscleGroups: (json['secondaryMuscleGroups'] as List<dynamic>)
      .map((e) => MuscleGroup.fromJson(e as String))
      .toList(),
  instructions: json['instructions'] as String,
  scope: ExerciseScope.fromJson(json['scope'] as String),
  deleted: json['deleted'] as bool,
  equipment: json['equipment'] == null
      ? null
      : Equipment.fromJson(json['equipment'] as String),
  videoUrl: json['videoUrl'] as String?,
);

Map<String, dynamic> _$ExerciseToJson(_Exercise instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'primaryMuscleGroup': instance.primaryMuscleGroup.toJson(),
  'secondaryMuscleGroups': instance.secondaryMuscleGroups
      .map((e) => e.toJson())
      .toList(),
  'instructions': instance.instructions,
  'scope': instance.scope.toJson(),
  'deleted': instance.deleted,
  'equipment': instance.equipment?.toJson(),
  'videoUrl': instance.videoUrl,
};
