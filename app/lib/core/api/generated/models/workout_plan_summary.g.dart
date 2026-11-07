// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_plan_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutPlanSummary _$WorkoutPlanSummaryFromJson(Map<String, dynamic> json) =>
    _WorkoutPlanSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      weeks: (json['weeks'] as num).toInt(),
      workoutCount: (json['workoutCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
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

Map<String, dynamic> _$WorkoutPlanSummaryToJson(_WorkoutPlanSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'weeks': instance.weeks,
      'workoutCount': instance.workoutCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'clientId': instance.clientId,
      'clientFirstName': instance.clientFirstName,
      'clientLastName': instance.clientLastName,
      'startDate': instance.startDate?.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
      'status': instance.status?.toJson(),
      'sourceTemplateId': instance.sourceTemplateId,
      'relationshipStatus': instance.relationshipStatus?.toJson(),
    };
