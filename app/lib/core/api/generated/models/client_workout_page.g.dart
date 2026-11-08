// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_workout_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientWorkoutPage _$ClientWorkoutPageFromJson(Map<String, dynamic> json) =>
    _ClientWorkoutPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => ClientWorkoutSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$ClientWorkoutPageToJson(_ClientWorkoutPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
