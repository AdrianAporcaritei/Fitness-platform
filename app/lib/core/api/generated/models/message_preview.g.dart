// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MessagePreview _$MessagePreviewFromJson(Map<String, dynamic> json) =>
    _MessagePreview(
      body: json['body'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
      mine: json['mine'] as bool,
    );

Map<String, dynamic> _$MessagePreviewToJson(_MessagePreview instance) =>
    <String, dynamic>{
      'body': instance.body,
      'sentAt': instance.sentAt.toIso8601String(),
      'mine': instance.mine,
    };
