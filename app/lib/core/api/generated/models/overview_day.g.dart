// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewDay _$OverviewDayFromJson(Map<String, dynamic> json) => _OverviewDay(
  eaten: Nutrients.fromJson(json['eaten'] as Map<String, dynamic>),
  target: json['target'] == null
      ? null
      : DayTarget.fromJson(json['target'] as Map<String, dynamic>),
  meals: (json['meals'] as List<dynamic>)
      .map((e) => OverviewMeal.fromJson(e as Map<String, dynamic>))
      .toList(),
  extras: OverviewExtras.fromJson(json['extras'] as Map<String, dynamic>),
  workouts: (json['workouts'] as List<dynamic>)
      .map((e) => OverviewWorkout.fromJson(e as Map<String, dynamic>))
      .toList(),
  missed: (json['missed'] as List<dynamic>)
      .map((e) => OverviewWorkout.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$OverviewDayToJson(_OverviewDay instance) =>
    <String, dynamic>{
      'eaten': instance.eaten.toJson(),
      'target': instance.target?.toJson(),
      'meals': instance.meals.map((e) => e.toJson()).toList(),
      'extras': instance.extras.toJson(),
      'workouts': instance.workouts.map((e) => e.toJson()).toList(),
      'missed': instance.missed.map((e) => e.toJson()).toList(),
    };
