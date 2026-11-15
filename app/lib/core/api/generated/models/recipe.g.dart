// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recipe _$RecipeFromJson(Map<String, dynamic> json) => _Recipe(
  id: json['id'] as String,
  title: json['title'] as String,
  language: RecipeLanguage.fromJson(json['language'] as String),
  description: json['description'] as String?,
  instructions: json['instructions'] as String?,
  servings: (json['servings'] as num).toInt(),
  prepMinutes: (json['prepMinutes'] as num?)?.toInt(),
  cookMinutes: (json['cookMinutes'] as num?)?.toInt(),
  visibility: RecipeVisibility.fromJson(json['visibility'] as String),
  kcal: json['kcal'] as num,
  proteinG: json['proteinG'] as num,
  carbsG: json['carbsG'] as num,
  fatG: json['fatG'] as num,
  fibreG: json['fibreG'] as num,
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$RecipeToJson(_Recipe instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'language': instance.language.toJson(),
  'description': instance.description,
  'instructions': instance.instructions,
  'servings': instance.servings,
  'prepMinutes': instance.prepMinutes,
  'cookMinutes': instance.cookMinutes,
  'visibility': instance.visibility.toJson(),
  'kcal': instance.kcal,
  'proteinG': instance.proteinG,
  'carbsG': instance.carbsG,
  'fatG': instance.fatG,
  'fibreG': instance.fibreG,
  'ingredients': instance.ingredients.map((e) => e.toJson()).toList(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
