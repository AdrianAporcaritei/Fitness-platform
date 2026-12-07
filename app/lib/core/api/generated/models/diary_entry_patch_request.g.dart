// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry_patch_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryEntryPatchRequest _$DiaryEntryPatchRequestFromJson(
  Map<String, dynamic> json,
) => _DiaryEntryPatchRequest(
  mealType: json['mealType'] == null
      ? null
      : MealType.fromJson(json['mealType'] as String),
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
  servings: json['servings'] as num?,
);

Map<String, dynamic> _$DiaryEntryPatchRequestToJson(
  _DiaryEntryPatchRequest instance,
) => <String, dynamic>{
  'mealType': instance.mealType?.toJson(),
  'quantityG': instance.quantityG,
  'portionCount': instance.portionCount,
  'servings': instance.servings,
};
