// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MeasurementList _$MeasurementListFromJson(Map<String, dynamic> json) =>
    _MeasurementList(
      items: (json['items'] as List<dynamic>)
          .map((e) => Measurement.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MeasurementListToJson(_MeasurementList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
