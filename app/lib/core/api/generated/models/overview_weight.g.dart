// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_weight.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewWeight _$OverviewWeightFromJson(Map<String, dynamic> json) =>
    _OverviewWeight(
      kg: json['kg'] as num,
      measuredOn: DateTime.parse(json['measuredOn'] as String),
      changeKg: json['changeKg'] as num?,
      comparedOn: json['comparedOn'] == null
          ? null
          : DateTime.parse(json['comparedOn'] as String),
    );

Map<String, dynamic> _$OverviewWeightToJson(_OverviewWeight instance) =>
    <String, dynamic>{
      'kg': instance.kg,
      'measuredOn': instance.measuredOn.toIso8601String(),
      'changeKg': instance.changeKg,
      'comparedOn': instance.comparedOn?.toIso8601String(),
    };
