// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Measurement _$MeasurementFromJson(Map<String, dynamic> json) => _Measurement(
  id: json['id'] as String,
  measuredOn: DateTime.parse(json['measuredOn'] as String),
  weightKg: json['weightKg'] as num?,
  bodyFatPct: json['bodyFatPct'] as num?,
  fatMassKg: json['fatMassKg'] as num?,
  musclePct: json['musclePct'] as num?,
  muscleMassKg: json['muscleMassKg'] as num?,
  waistCm: json['waistCm'] as num?,
  hipsCm: json['hipsCm'] as num?,
  chestCm: json['chestCm'] as num?,
  armCm: json['armCm'] as num?,
  thighCm: json['thighCm'] as num?,
  notes: json['notes'] as String?,
  recordedBy: json['recordedBy'] == null
      ? null
      : Author.fromJson(json['recordedBy'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  canEdit: json['canEdit'] as bool,
);

Map<String, dynamic> _$MeasurementToJson(_Measurement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'measuredOn': instance.measuredOn.toIso8601String(),
      'weightKg': instance.weightKg,
      'bodyFatPct': instance.bodyFatPct,
      'fatMassKg': instance.fatMassKg,
      'musclePct': instance.musclePct,
      'muscleMassKg': instance.muscleMassKg,
      'waistCm': instance.waistCm,
      'hipsCm': instance.hipsCm,
      'chestCm': instance.chestCm,
      'armCm': instance.armCm,
      'thighCm': instance.thighCm,
      'notes': instance.notes,
      'recordedBy': instance.recordedBy?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'canEdit': instance.canEdit,
    };
