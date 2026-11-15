// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealRequest _$MealRequestFromJson(Map<String, dynamic> json) => _MealRequest(
  mealType: MealType.fromJson(json['mealType'] as String),
  items: (json['items'] as List<dynamic>)
      .map((e) => MealItemRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  name: json['name'] as String?,
  timeOfDay: json['timeOfDay'] as String?,
);

Map<String, dynamic> _$MealRequestToJson(_MealRequest instance) =>
    <String, dynamic>{
      'mealType': instance.mealType.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'name': instance.name,
      'timeOfDay': instance.timeOfDay,
    };
