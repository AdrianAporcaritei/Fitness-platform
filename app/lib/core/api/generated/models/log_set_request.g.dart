// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_set_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LogSetRequest _$LogSetRequestFromJson(Map<String, dynamic> json) =>
    _LogSetRequest(
      done: json['done'] as bool,
      actualReps: (json['actualReps'] as num?)?.toInt(),
      actualWeightKg: json['actualWeightKg'] as num?,
      actualRpe: json['actualRpe'] as num?,
    );

Map<String, dynamic> _$LogSetRequestToJson(_LogSetRequest instance) =>
    <String, dynamic>{
      'done': instance.done,
      'actualReps': instance.actualReps,
      'actualWeightKg': instance.actualWeightKg,
      'actualRpe': instance.actualRpe,
    };
