// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_health_note_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SaveHealthNoteRequest _$SaveHealthNoteRequestFromJson(
  Map<String, dynamic> json,
) => _SaveHealthNoteRequest(
  type: HealthNoteType.fromJson(json['type'] as String),
  description: json['description'] as String,
  sinceDate: json['sinceDate'] == null
      ? null
      : DateTime.parse(json['sinceDate'] as String),
);

Map<String, dynamic> _$SaveHealthNoteRequestToJson(
  _SaveHealthNoteRequest instance,
) => <String, dynamic>{
  'type': instance.type.toJson(),
  'description': instance.description,
  'sinceDate': instance.sinceDate?.toIso8601String(),
};
