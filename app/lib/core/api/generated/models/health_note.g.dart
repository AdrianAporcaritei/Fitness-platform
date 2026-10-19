// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HealthNote _$HealthNoteFromJson(Map<String, dynamic> json) => _HealthNote(
  id: json['id'] as String,
  type: HealthNoteType.fromJson(json['type'] as String),
  description: json['description'] as String,
  sinceDate: json['sinceDate'] == null
      ? null
      : DateTime.parse(json['sinceDate'] as String),
  active: json['active'] as bool,
  createdBy: json['createdBy'] == null
      ? null
      : Author.fromJson(json['createdBy'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  canEdit: json['canEdit'] as bool,
  canChangeStatus: json['canChangeStatus'] as bool,
);

Map<String, dynamic> _$HealthNoteToJson(_HealthNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type.toJson(),
      'description': instance.description,
      'sinceDate': instance.sinceDate?.toIso8601String(),
      'active': instance.active,
      'createdBy': instance.createdBy?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'canEdit': instance.canEdit,
      'canChangeStatus': instance.canChangeStatus,
    };
