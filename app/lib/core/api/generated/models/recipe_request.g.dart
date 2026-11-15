// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeRequest _$RecipeRequestFromJson(Map<String, dynamic> json) =>
    _RecipeRequest(
      title: json['title'] as String,
      servings: (json['servings'] as num).toInt(),
      visibility: RecipeVisibility.fromJson(json['visibility'] as String),
      ingredients: (json['ingredients'] as List<dynamic>)
          .map(
            (e) => RecipeIngredientRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      description: json['description'] as String?,
      instructions: json['instructions'] as String?,
      prepMinutes: (json['prepMinutes'] as num?)?.toInt(),
      cookMinutes: (json['cookMinutes'] as num?)?.toInt(),
    );

Map<String, dynamic> _$RecipeRequestToJson(_RecipeRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'servings': instance.servings,
      'visibility': instance.visibility.toJson(),
      'ingredients': instance.ingredients.map((e) => e.toJson()).toList(),
      'description': instance.description,
      'instructions': instance.instructions,
      'prepMinutes': instance.prepMinutes,
      'cookMinutes': instance.cookMinutes,
    };
