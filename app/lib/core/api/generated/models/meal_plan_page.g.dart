// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanPage _$MealPlanPageFromJson(Map<String, dynamic> json) =>
    _MealPlanPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => MealPlanSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$MealPlanPageToJson(_MealPlanPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
