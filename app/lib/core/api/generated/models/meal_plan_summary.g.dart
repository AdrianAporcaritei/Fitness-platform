// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanSummary _$MealPlanSummaryFromJson(Map<String, dynamic> json) =>
    _MealPlanSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      cycleDays: (json['cycleDays'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$MealPlanSummaryToJson(_MealPlanSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'cycleDays': instance.cycleDays,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
