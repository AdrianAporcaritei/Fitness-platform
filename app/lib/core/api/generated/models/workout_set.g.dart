// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutSet _$WorkoutSetFromJson(Map<String, dynamic> json) => _WorkoutSet(
  setType: SetType.fromJson(json['setType'] as String),
  reps: (json['reps'] as num).toInt(),
  actualReps: (json['actualReps'] as num?)?.toInt(),
  actualWeightKg: json['actualWeightKg'] as num?,
  actualRpe: json['actualRpe'] as num?,
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  weightKg: json['weightKg'] as num?,
  rpe: json['rpe'] as num?,
);

Map<String, dynamic> _$WorkoutSetToJson(_WorkoutSet instance) =>
    <String, dynamic>{
      'setType': instance.setType.toJson(),
      'reps': instance.reps,
      'actualReps': instance.actualReps,
      'actualWeightKg': instance.actualWeightKg,
      'actualRpe': instance.actualRpe,
      'completedAt': instance.completedAt?.toIso8601String(),
      'weightKg': instance.weightKg,
      'rpe': instance.rpe,
    };
