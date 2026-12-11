// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_workout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewWorkout _$OverviewWorkoutFromJson(Map<String, dynamic> json) =>
    _OverviewWorkout(
      workout: ClientWorkoutSummary.fromJson(
        json['workout'] as Map<String, dynamic>,
      ),
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => ExerciseLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      moreExercises: (json['moreExercises'] as num).toInt(),
    );

Map<String, dynamic> _$OverviewWorkoutToJson(_OverviewWorkout instance) =>
    <String, dynamic>{
      'workout': instance.workout.toJson(),
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
      'moreExercises': instance.moreExercises,
    };
