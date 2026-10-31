// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_list_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkoutListItem _$WorkoutListItemFromJson(Map<String, dynamic> json) =>
    _WorkoutListItem(
      id: json['id'] as String,
      name: json['name'] as String,
      exerciseCount: (json['exerciseCount'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$WorkoutListItemToJson(_WorkoutListItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'exerciseCount': instance.exerciseCount,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
