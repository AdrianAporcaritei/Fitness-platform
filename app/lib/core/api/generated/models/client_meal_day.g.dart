// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_meal_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientMealDay _$ClientMealDayFromJson(Map<String, dynamic> json) =>
    _ClientMealDay(
      date: DateTime.parse(json['date'] as String),
      today: DateTime.parse(json['today'] as String),
      planId: json['planId'] as String,
      planName: json['planName'] as String,
      planStatus: ClientMealDayPlanStatus.fromJson(
        json['planStatus'] as String,
      ),
      dayIndex: (json['dayIndex'] as num).toInt(),
      notes: json['notes'] as String?,
      editable: json['editable'] as bool,
      meals: (json['meals'] as List<dynamic>)
          .map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList(),
      totals: Nutrients.fromJson(json['totals'] as Map<String, dynamic>),
      target: json['target'] == null
          ? null
          : DayTarget.fromJson(json['target'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ClientMealDayToJson(_ClientMealDay instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'today': instance.today.toIso8601String(),
      'planId': instance.planId,
      'planName': instance.planName,
      'planStatus': instance.planStatus.toJson(),
      'dayIndex': instance.dayIndex,
      'notes': instance.notes,
      'editable': instance.editable,
      'meals': instance.meals.map((e) => e.toJson()).toList(),
      'totals': instance.totals.toJson(),
      'target': instance.target?.toJson(),
    };
