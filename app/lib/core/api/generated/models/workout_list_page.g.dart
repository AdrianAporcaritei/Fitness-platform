// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_list_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutListPage _$WorkoutListPageFromJson(Map<String, dynamic> json) =>
    _WorkoutListPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => WorkoutListItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$WorkoutListPageToJson(_WorkoutListPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
