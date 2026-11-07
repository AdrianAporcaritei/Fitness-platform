// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutPlan _$WorkoutPlanFromJson(Map<String, dynamic> json) => _WorkoutPlan(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  weeks: (json['weeks'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  workouts: (json['workouts'] as List<dynamic>)
      .map((e) => PlanWorkoutSummary.fromJson(e as Map<String, dynamic>))
      .toList(),
  clientId: json['clientId'] as String?,
  clientFirstName: json['clientFirstName'] as String?,
  clientLastName: json['clientLastName'] as String?,
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
  endDate: json['endDate'] == null
      ? null
      : DateTime.parse(json['endDate'] as String),
  status: json['status'] == null
      ? null
      : WorkoutPlanStatus.fromJson(json['status'] as String),
  sourceTemplateId: json['sourceTemplateId'] as String?,
  relationshipStatus: json['relationshipStatus'] == null
      ? null
      : CurrentRelationshipStatus.fromJson(
          json['relationshipStatus'] as String,
        ),
);

Map<String, dynamic> _$WorkoutPlanToJson(_WorkoutPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'weeks': instance.weeks,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'workouts': instance.workouts.map((e) => e.toJson()).toList(),
      'clientId': instance.clientId,
      'clientFirstName': instance.clientFirstName,
      'clientLastName': instance.clientLastName,
      'startDate': instance.startDate?.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
      'status': instance.status?.toJson(),
      'sourceTemplateId': instance.sourceTemplateId,
      'relationshipStatus': instance.relationshipStatus?.toJson(),
    };
