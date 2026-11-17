// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_day_range.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealDayRange _$MealDayRangeFromJson(Map<String, dynamic> json) =>
    _MealDayRange(
      today: DateTime.parse(json['today'] as String),
      from: DateTime.parse(json['from'] as String),
      to: DateTime.parse(json['to'] as String),
      days: (json['days'] as List<dynamic>)
          .map((e) => MealDaySummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MealDayRangeToJson(_MealDayRange instance) =>
    <String, dynamic>{
      'today': instance.today.toIso8601String(),
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'days': instance.days.map((e) => e.toJson()).toList(),
    };
