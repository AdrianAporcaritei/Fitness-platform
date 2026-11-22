// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItemPatch _$MealItemPatchFromJson(Map<String, dynamic> json) =>
    _MealItemPatch(
      quantityG: json['quantityG'] as num?,
      portionCount: json['portionCount'] as num?,
      servings: json['servings'] as num?,
      removed: json['removed'] as bool?,
    );

Map<String, dynamic> _$MealItemPatchToJson(_MealItemPatch instance) =>
    <String, dynamic>{
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'servings': instance.servings,
      'removed': instance.removed,
    };
