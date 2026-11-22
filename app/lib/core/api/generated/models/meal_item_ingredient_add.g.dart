// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item_ingredient_add.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItemIngredientAdd _$MealItemIngredientAddFromJson(
  Map<String, dynamic> json,
) => _MealItemIngredientAdd(
  foodId: json['foodId'] as String,
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
);

Map<String, dynamic> _$MealItemIngredientAddToJson(
  _MealItemIngredientAdd instance,
) => <String, dynamic>{
  'foodId': instance.foodId,
  'quantityG': instance.quantityG,
  'portionCount': instance.portionCount,
};
