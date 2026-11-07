// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_plan_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutPlanPage _$WorkoutPlanPageFromJson(Map<String, dynamic> json) =>
    _WorkoutPlanPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => WorkoutPlanSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$WorkoutPlanPageToJson(_WorkoutPlanPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
