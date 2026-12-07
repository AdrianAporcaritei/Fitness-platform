// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Meal _$MealFromJson(Map<String, dynamic> json) => _Meal(
  id: json['id'] as String,
  mealType: MealType.fromJson(json['mealType'] as String),
  name: json['name'] as String?,
  timeOfDay: json['timeOfDay'] as String?,
  eatenAt: json['eatenAt'] == null
      ? null
      : DateTime.parse(json['eatenAt'] as String),
  items: (json['items'] as List<dynamic>)
      .map((e) => MealItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  totals: Nutrients.fromJson(json['totals'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MealToJson(_Meal instance) => <String, dynamic>{
  'id': instance.id,
  'mealType': instance.mealType.toJson(),
  'name': instance.name,
  'timeOfDay': instance.timeOfDay,
  'eatenAt': instance.eatenAt?.toIso8601String(),
  'items': instance.items.map((e) => e.toJson()).toList(),
  'totals': instance.totals.toJson(),
};
