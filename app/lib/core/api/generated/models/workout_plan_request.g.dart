// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_plan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutPlanRequest _$WorkoutPlanRequestFromJson(Map<String, dynamic> json) =>
    _WorkoutPlanRequest(
      name: json['name'] as String,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$WorkoutPlanRequestToJson(_WorkoutPlanRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
    };
