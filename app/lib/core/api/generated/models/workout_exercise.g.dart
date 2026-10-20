// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_exercise.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutExercise _$WorkoutExerciseFromJson(Map<String, dynamic> json) =>
    _WorkoutExercise(
      exerciseId: json['exerciseId'] as String,
      name: json['name'] as String,
      primaryMuscleGroup: MuscleGroup.fromJson(
        json['primaryMuscleGroup'] as String,
      ),
      scope: ExerciseScope.fromJson(json['scope'] as String),
      deleted: json['deleted'] as bool,
      sets: (json['sets'] as List<dynamic>)
          .map((e) => WorkoutSet.fromJson(e as Map<String, dynamic>))
          .toList(),
      equipment: json['equipment'] == null
          ? null
          : Equipment.fromJson(json['equipment'] as String),
      supersetGroup: (json['supersetGroup'] as num?)?.toInt(),
      restSeconds: (json['restSeconds'] as num?)?.toInt(),
      coachNotes: json['coachNotes'] as String?,
    );

Map<String, dynamic> _$WorkoutExerciseToJson(_WorkoutExercise instance) =>
    <String, dynamic>{
      'exerciseId': instance.exerciseId,
      'name': instance.name,
      'primaryMuscleGroup': instance.primaryMuscleGroup.toJson(),
      'scope': instance.scope.toJson(),
      'deleted': instance.deleted,
      'sets': instance.sets.map((e) => e.toJson()).toList(),
      'equipment': instance.equipment?.toJson(),
      'supersetGroup': instance.supersetGroup,
      'restSeconds': instance.restSeconds,
      'coachNotes': instance.coachNotes,
    };
