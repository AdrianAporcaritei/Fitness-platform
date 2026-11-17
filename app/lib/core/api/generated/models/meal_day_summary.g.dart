// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_day_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealDaySummary _$MealDaySummaryFromJson(Map<String, dynamic> json) =>
    _MealDaySummary(
      date: DateTime.parse(json['date'] as String),
      planId: json['planId'] as String,
      totals: Nutrients.fromJson(json['totals'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MealDaySummaryToJson(_MealDaySummary instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'planId': instance.planId,
      'totals': instance.totals.toJson(),
    };
