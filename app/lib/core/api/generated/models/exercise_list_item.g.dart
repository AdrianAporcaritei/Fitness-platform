// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_list_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExerciseListItem _$ExerciseListItemFromJson(Map<String, dynamic> json) =>
    _ExerciseListItem(
      id: json['id'] as String,
      name: json['name'] as String,
      primaryMuscleGroup: MuscleGroup.fromJson(
        json['primaryMuscleGroup'] as String,
      ),
      secondaryMuscleGroups: (json['secondaryMuscleGroups'] as List<dynamic>)
          .map((e) => MuscleGroup.fromJson(e as String))
          .toList(),
      scope: ExerciseScope.fromJson(json['scope'] as String),
      equipment: json['equipment'] == null
          ? null
          : Equipment.fromJson(json['equipment'] as String),
    );

Map<String, dynamic> _$ExerciseListItemToJson(_ExerciseListItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'primaryMuscleGroup': instance.primaryMuscleGroup.toJson(),
      'secondaryMuscleGroups': instance.secondaryMuscleGroups
          .map((e) => e.toJson())
          .toList(),
      'scope': instance.scope.toJson(),
      'equipment': instance.equipment?.toJson(),
    };
