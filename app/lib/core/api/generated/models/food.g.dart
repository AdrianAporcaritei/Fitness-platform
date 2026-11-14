// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Food _$FoodFromJson(Map<String, dynamic> json) => _Food(
  id: json['id'] as String,
  name: json['name'] as String,
  kcal100g: json['kcal100g'] as num,
  protein100g: json['protein100g'] as num,
  carbs100g: json['carbs100g'] as num,
  fat100g: json['fat100g'] as num,
  fibre100g: json['fibre100g'] as num?,
  portionName: json['portionName'] as String?,
  portionG: json['portionG'] as num?,
  owner: FoodOwner.fromJson(json['owner'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$FoodToJson(_Food instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'kcal100g': instance.kcal100g,
  'protein100g': instance.protein100g,
  'carbs100g': instance.carbs100g,
  'fat100g': instance.fat100g,
  'fibre100g': instance.fibre100g,
  'portionName': instance.portionName,
  'portionG': instance.portionG,
  'owner': instance.owner.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
