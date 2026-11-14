// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FoodPage _$FoodPageFromJson(Map<String, dynamic> json) => _FoodPage(
  items: (json['items'] as List<dynamic>)
      .map((e) => Food.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
  totalItems: (json['totalItems'] as num).toInt(),
  totalPages: (json['totalPages'] as num).toInt(),
);

Map<String, dynamic> _$FoodPageToJson(_FoodPage instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': instance.page,
  'size': instance.size,
  'totalItems': instance.totalItems,
  'totalPages': instance.totalPages,
};
