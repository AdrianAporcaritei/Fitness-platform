// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_meal_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientMealPlan _$ClientMealPlanFromJson(Map<String, dynamic> json) =>
    _ClientMealPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      templateId: json['templateId'] as String?,
      cycleDays: (json['cycleDays'] as num).toInt(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      lengthDays: (json['lengthDays'] as num).toInt(),
      status: ClientMealPlanStatus.fromJson(json['status'] as String),
      endedAt: json['endedAt'] == null
          ? null
          : DateTime.parse(json['endedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ClientMealPlanToJson(_ClientMealPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'templateId': instance.templateId,
      'cycleDays': instance.cycleDays,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'lengthDays': instance.lengthDays,
      'status': instance.status.toJson(),
      'endedAt': instance.endedAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
