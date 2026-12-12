// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attention_reason.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttentionReason _$AttentionReasonFromJson(Map<String, dynamic> json) =>
    _AttentionReason(
      type: AttentionReasonType.fromJson(json['type'] as String),
      count: (json['count'] as num?)?.toInt(),
      ofDays: (json['ofDays'] as num?)?.toInt(),
      since: json['since'] == null
          ? null
          : DateTime.parse(json['since'] as String),
    );

Map<String, dynamic> _$AttentionReasonToJson(_AttentionReason instance) =>
    <String, dynamic>{
      'type': instance.type.toJson(),
      'count': instance.count,
      'ofDays': instance.ofDays,
      'since': instance.since?.toIso8601String(),
    };
