// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItem _$MealItemFromJson(Map<String, dynamic> json) => _MealItem(
  id: json['id'] as String,
  kind: MealItemKind.fromJson(json['kind'] as String),
  foodId: json['foodId'] as String?,
  foodName: json['foodName'] as String?,
  foodOwner: json['foodOwner'] == null
      ? null
      : FoodOwner.fromJson(json['foodOwner'] as String),
  foodDeleted: json['foodDeleted'] as bool?,
  portionName: json['portionName'] as String?,
  portionG: json['portionG'] as num?,
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
  recipeId: json['recipeId'] as String?,
  recipeTitle: json['recipeTitle'] as String?,
  recipeDeleted: json['recipeDeleted'] as bool?,
  servings: json['servings'] as num?,
  originalQuantityG: json['originalQuantityG'] as num?,
  originalPortionCount: json['originalPortionCount'] as num?,
  originalServings: json['originalServings'] as num?,
  addedByClient: json['addedByClient'] as bool,
  removed: json['removed'] as bool,
  nutrients: Nutrients.fromJson(json['nutrients'] as Map<String, dynamic>),
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => MealItemIngredient.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MealItemToJson(_MealItem instance) => <String, dynamic>{
  'id': instance.id,
  'kind': instance.kind.toJson(),
  'foodId': instance.foodId,
  'foodName': instance.foodName,
  'foodOwner': instance.foodOwner?.toJson(),
  'foodDeleted': instance.foodDeleted,
  'portionName': instance.portionName,
  'portionG': instance.portionG,
  'quantityG': instance.quantityG,
  'portionCount': instance.portionCount,
  'recipeId': instance.recipeId,
  'recipeTitle': instance.recipeTitle,
  'recipeDeleted': instance.recipeDeleted,
  'servings': instance.servings,
  'originalQuantityG': instance.originalQuantityG,
  'originalPortionCount': instance.originalPortionCount,
  'originalServings': instance.originalServings,
  'addedByClient': instance.addedByClient,
  'removed': instance.removed,
  'nutrients': instance.nutrients.toJson(),
  'ingredients': instance.ingredients.map((e) => e.toJson()).toList(),
};
