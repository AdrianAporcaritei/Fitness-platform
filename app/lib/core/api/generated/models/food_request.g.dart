// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FoodRequest _$FoodRequestFromJson(Map<String, dynamic> json) => _FoodRequest(
  name: json['name'] as String,
  kcal100g: json['kcal100g'] as num,
  protein100g: json['protein100g'] as num,
  carbs100g: json['carbs100g'] as num,
  fat100g: json['fat100g'] as num,
  fibre100g: json['fibre100g'] as num?,
  portionName: json['portionName'] as String?,
  portionG: json['portionG'] as num?,
);

Map<String, dynamic> _$FoodRequestToJson(_FoodRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'kcal100g': instance.kcal100g,
      'protein100g': instance.protein100g,
      'carbs100g': instance.carbs100g,
      'fat100g': instance.fat100g,
      'fibre100g': instance.fibre100g,
      'portionName': instance.portionName,
      'portionG': instance.portionG,
    };
