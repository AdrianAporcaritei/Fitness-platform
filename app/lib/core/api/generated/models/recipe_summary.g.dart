// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeSummary _$RecipeSummaryFromJson(Map<String, dynamic> json) =>
    _RecipeSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      servings: (json['servings'] as num).toInt(),
      visibility: RecipeVisibility.fromJson(json['visibility'] as String),
      kcal: json['kcal'] as num,
      proteinG: json['proteinG'] as num,
      carbsG: json['carbsG'] as num,
      fatG: json['fatG'] as num,
      fibreG: json['fibreG'] as num,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$RecipeSummaryToJson(_RecipeSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'servings': instance.servings,
      'visibility': instance.visibility.toJson(),
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
      'fibreG': instance.fibreG,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
