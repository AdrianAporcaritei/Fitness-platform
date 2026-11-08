// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_workout_set_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientWorkoutSetResponse _$ClientWorkoutSetResponseFromJson(
  Map<String, dynamic> json,
) => _ClientWorkoutSetResponse(
  id: json['id'] as String,
  setNumber: (json['setNumber'] as num).toInt(),
  setType: SetType.fromJson(json['setType'] as String),
  plannedReps: (json['plannedReps'] as num).toInt(),
  plannedWeightKg: json['plannedWeightKg'] as num?,
  plannedRpe: json['plannedRpe'] as num?,
  done: json['done'] as bool,
  actualReps: (json['actualReps'] as num?)?.toInt(),
  actualWeightKg: json['actualWeightKg'] as num?,
  actualRpe: json['actualRpe'] as num?,
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
);

Map<String, dynamic> _$ClientWorkoutSetResponseToJson(
  _ClientWorkoutSetResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'setNumber': instance.setNumber,
  'setType': instance.setType.toJson(),
  'plannedReps': instance.plannedReps,
  'plannedWeightKg': instance.plannedWeightKg,
  'plannedRpe': instance.plannedRpe,
  'done': instance.done,
  'actualReps': instance.actualReps,
  'actualWeightKg': instance.actualWeightKg,
  'actualRpe': instance.actualRpe,
  'completedAt': instance.completedAt?.toIso8601String(),
};
