// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_details_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanDetailsRequest _$MealPlanDetailsRequestFromJson(
  Map<String, dynamic> json,
) => _MealPlanDetailsRequest(
  name: json['name'] as String,
  description: json['description'] as String?,
);

Map<String, dynamic> _$MealPlanDetailsRequestToJson(
  _MealPlanDetailsRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
};
