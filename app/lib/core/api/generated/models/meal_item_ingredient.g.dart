// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item_ingredient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItemIngredient _$MealItemIngredientFromJson(Map<String, dynamic> json) =>
    _MealItemIngredient(
      id: json['id'] as String,
      foodId: json['foodId'] as String,
      foodName: json['foodName'] as String,
      foodOwner: FoodOwner.fromJson(json['foodOwner'] as String),
      foodDeleted: json['foodDeleted'] as bool,
      quantityG: json['quantityG'] as num,
      portionCount: json['portionCount'] as num?,
      originalQuantityG: json['originalQuantityG'] as num?,
      addedByClient: json['addedByClient'] as bool,
      removed: json['removed'] as bool,
      nutrients: Nutrients.fromJson(json['nutrients'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MealItemIngredientToJson(_MealItemIngredient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'foodId': instance.foodId,
      'foodName': instance.foodName,
      'foodOwner': instance.foodOwner.toJson(),
      'foodDeleted': instance.foodDeleted,
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'originalQuantityG': instance.originalQuantityG,
      'addedByClient': instance.addedByClient,
      'removed': instance.removed,
      'nutrients': instance.nutrients.toJson(),
    };
