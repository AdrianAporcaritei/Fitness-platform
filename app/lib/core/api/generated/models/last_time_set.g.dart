// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_time_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LastTimeSet _$LastTimeSetFromJson(Map<String, dynamic> json) => _LastTimeSet(
  reps: (json['reps'] as num).toInt(),
  weightKg: json['weightKg'] as num?,
  rpe: json['rpe'] as num?,
);

Map<String, dynamic> _$LastTimeSetToJson(_LastTimeSet instance) =>
    <String, dynamic>{
      'reps': instance.reps,
      'weightKg': instance.weightKg,
      'rpe': instance.rpe,
    };
