// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlanDay _$MealPlanDayFromJson(Map<String, dynamic> json) => _MealPlanDay(
  dayIndex: (json['dayIndex'] as num).toInt(),
  notes: json['notes'] as String?,
  meals: (json['meals'] as List<dynamic>)
      .map((e) => Meal.fromJson(e as Map<String, dynamic>))
      .toList(),
  totals: Nutrients.fromJson(json['totals'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MealPlanDayToJson(_MealPlanDay instance) =>
    <String, dynamic>{
      'dayIndex': instance.dayIndex,
      'notes': instance.notes,
      'meals': instance.meals.map((e) => e.toJson()).toList(),
      'totals': instance.totals.toJson(),
    };
