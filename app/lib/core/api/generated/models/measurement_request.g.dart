// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'measurement_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MeasurementRequest _$MeasurementRequestFromJson(Map<String, dynamic> json) =>
    _MeasurementRequest(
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
    );

Map<String, dynamic> _$MeasurementRequestToJson(_MeasurementRequest instance) =>
    <String, dynamic>{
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
    };
