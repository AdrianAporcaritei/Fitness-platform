// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_day_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanDayRequest _$MealPlanDayRequestFromJson(Map<String, dynamic> json) =>
    _MealPlanDayRequest(
      meals: (json['meals'] as List<dynamic>)
          .map((e) => MealRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$MealPlanDayRequestToJson(_MealPlanDayRequest instance) =>
    <String, dynamic>{
      'meals': instance.meals.map((e) => e.toJson()).toList(),
      'notes': instance.notes,
    };
