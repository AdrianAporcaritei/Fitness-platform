// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attention_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttentionItem _$AttentionItemFromJson(Map<String, dynamic> json) =>
    _AttentionItem(
      kind: AttentionItemKind.fromJson(json['kind'] as String),
      id: json['id'] as String,
      name: json['name'] as String,
      reasons: (json['reasons'] as List<dynamic>)
          .map((e) => AttentionReason.fromJson(e as Map<String, dynamic>))
          .toList(),
      avatar: json['avatar'] as String?,
    );

Map<String, dynamic> _$AttentionItemToJson(_AttentionItem instance) =>
    <String, dynamic>{
      'kind': instance.kind.toJson(),
      'id': instance.id,
      'name': instance.name,
      'reasons': instance.reasons.map((e) => e.toJson()).toList(),
      'avatar': instance.avatar,
    };
