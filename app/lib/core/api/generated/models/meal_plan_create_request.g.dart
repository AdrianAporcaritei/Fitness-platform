// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanCreateRequest _$MealPlanCreateRequestFromJson(
  Map<String, dynamic> json,
) => _MealPlanCreateRequest(
  name: json['name'] as String,
  cycleDays: (json['cycleDays'] as num?)?.toInt() ?? 7,
  description: json['description'] as String?,
);

Map<String, dynamic> _$MealPlanCreateRequestToJson(
  _MealPlanCreateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'cycleDays': instance.cycleDays,
  'description': instance.description,
};
