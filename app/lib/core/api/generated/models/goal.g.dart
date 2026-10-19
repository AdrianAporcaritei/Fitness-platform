// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Goal _$GoalFromJson(Map<String, dynamic> json) => _Goal(
  id: json['id'] as String,
  type: GoalType.fromJson(json['type'] as String),
  description: json['description'] as String?,
  startValue: json['startValue'] as num?,
  targetValue: json['targetValue'] as num?,
  unit: json['unit'] == null ? null : GoalUnit.fromJson(json['unit'] as String),
  targetDate: json['targetDate'] == null
      ? null
      : DateTime.parse(json['targetDate'] as String),
  status: GoalStatus.fromJson(json['status'] as String),
  setBy: json['setBy'] == null
      ? null
      : Author.fromJson(json['setBy'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  closedAt: json['closedAt'] == null
      ? null
      : DateTime.parse(json['closedAt'] as String),
  canEdit: json['canEdit'] as bool,
  canChangeStatus: json['canChangeStatus'] as bool,
);

Map<String, dynamic> _$GoalToJson(_Goal instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type.toJson(),
  'description': instance.description,
  'startValue': instance.startValue,
  'targetValue': instance.targetValue,
  'unit': instance.unit?.toJson(),
  'targetDate': instance.targetDate?.toIso8601String(),
  'status': instance.status.toJson(),
  'setBy': instance.setBy?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'closedAt': instance.closedAt?.toIso8601String(),
  'canEdit': instance.canEdit,
  'canChangeStatus': instance.canChangeStatus,
};
