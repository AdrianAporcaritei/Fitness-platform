// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryDay _$DiaryDayFromJson(Map<String, dynamic> json) => _DiaryDay(
  date: DateTime.parse(json['date'] as String),
  today: DateTime.parse(json['today'] as String),
  loggable: json['loggable'] as bool,
  mealsTickable: json['mealsTickable'] as bool,
  mealDay: json['mealDay'] == null
      ? null
      : ClientMealDay.fromJson(json['mealDay'] as Map<String, dynamic>),
  extras: (json['extras'] as List<dynamic>)
      .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
      .toList(),
  notes: json['notes'] as String?,
  totals: DiaryTotals.fromJson(json['totals'] as Map<String, dynamic>),
  target: json['target'] == null
      ? null
      : DayTarget.fromJson(json['target'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DiaryDayToJson(_DiaryDay instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'today': instance.today.toIso8601String(),
  'loggable': instance.loggable,
  'mealsTickable': instance.mealsTickable,
  'mealDay': instance.mealDay?.toJson(),
  'extras': instance.extras.map((e) => e.toJson()).toList(),
  'notes': instance.notes,
  'totals': instance.totals.toJson(),
  'target': instance.target?.toJson(),
};
