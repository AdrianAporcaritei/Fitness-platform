// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExerciseLine _$ExerciseLineFromJson(Map<String, dynamic> json) =>
    _ExerciseLine(
      name: json['name'] as String,
      sets: (json['sets'] as num).toInt(),
      reps: (json['reps'] as num?)?.toInt(),
      kg: json['kg'] as num?,
    );

Map<String, dynamic> _$ExerciseLineToJson(_ExerciseLine instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sets': instance.sets,
      'reps': instance.reps,
      'kg': instance.kg,
    };
