// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ingredient_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeIngredientRequest _$RecipeIngredientRequestFromJson(
  Map<String, dynamic> json,
) => _RecipeIngredientRequest(
  foodId: json['foodId'] as String,
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
);

Map<String, dynamic> _$RecipeIngredientRequestToJson(
  _RecipeIngredientRequest instance,
) => <String, dynamic>{
  'foodId': instance.foodId,
  'quantityG': instance.quantityG,
  'portionCount': instance.portionCount,
};
