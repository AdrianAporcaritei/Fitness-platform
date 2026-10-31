// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutSet _$WorkoutSetFromJson(Map<String, dynamic> json) => _WorkoutSet(
  setType: SetType.fromJson(json['setType'] as String),
  reps: (json['reps'] as num).toInt(),
  weightKg: json['weightKg'] as num?,
  rpe: json['rpe'] as num?,
);

Map<String, dynamic> _$WorkoutSetToJson(_WorkoutSet instance) =>
    <String, dynamic>{
      'setType': instance.setType.toJson(),
      'reps': instance.reps,
      'weightKg': instance.weightKg,
      'rpe': instance.rpe,
    };
