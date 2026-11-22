// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item_ingredient_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItemIngredientPatch _$MealItemIngredientPatchFromJson(
  Map<String, dynamic> json,
) => _MealItemIngredientPatch(
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
  removed: json['removed'] as bool?,
);

Map<String, dynamic> _$MealItemIngredientPatchToJson(
  _MealItemIngredientPatch instance,
) => <String, dynamic>{
  'quantityG': instance.quantityG,
  'portionCount': instance.portionCount,
  'removed': instance.removed,
};
