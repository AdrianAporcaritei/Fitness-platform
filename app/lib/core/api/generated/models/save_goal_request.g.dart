// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_goal_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SaveGoalRequest _$SaveGoalRequestFromJson(Map<String, dynamic> json) =>
    _SaveGoalRequest(
      type: GoalType.fromJson(json['type'] as String),
      description: json['description'] as String?,
      startValue: json['startValue'] as num?,
      targetValue: json['targetValue'] as num?,
      unit: json['unit'] == null
          ? null
          : GoalUnit.fromJson(json['unit'] as String),
      targetDate: json['targetDate'] == null
          ? null
          : DateTime.parse(json['targetDate'] as String),
    );

Map<String, dynamic> _$SaveGoalRequestToJson(_SaveGoalRequest instance) =>
    <String, dynamic>{
      'type': instance.type.toJson(),
      'description': instance.description,
      'startValue': instance.startValue,
      'targetValue': instance.targetValue,
      'unit': instance.unit?.toJson(),
      'targetDate': instance.targetDate?.toIso8601String(),
    };
