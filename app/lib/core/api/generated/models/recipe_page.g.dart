// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipePage _$RecipePageFromJson(Map<String, dynamic> json) => _RecipePage(
  items: (json['items'] as List<dynamic>)
      .map((e) => RecipeSummary.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
  totalItems: (json['totalItems'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
);

Map<String, dynamic> _$RecipePageToJson(_RecipePage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
