// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_set_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutSetRequest _$WorkoutSetRequestFromJson(Map<String, dynamic> json) =>
    _WorkoutSetRequest(
      setType: SetType.fromJson(json['setType'] as String),
      reps: (json['reps'] as num).toInt(),
      weightKg: json['weightKg'] as num?,
      rpe: json['rpe'] as num?,
    );

Map<String, dynamic> _$WorkoutSetRequestToJson(_WorkoutSetRequest instance) =>
    <String, dynamic>{
      'setType': instance.setType.toJson(),
      'reps': instance.reps,
      'weightKg': instance.weightKg,
      'rpe': instance.rpe,
    };
