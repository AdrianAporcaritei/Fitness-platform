// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';

part 'measurement.freezed.dart';
part 'measurement.g.dart';

@Freezed()
abstract class Measurement with _$Measurement {
  const factory Measurement({
    required String id,
    required DateTime measuredOn,
    required num? weightKg,
    required num? bodyFatPct,
    required num? fatMassKg,
    required num? musclePct,
    required num? muscleMassKg,
    required num? waistCm,
    required num? hipsCm,
    required num? chestCm,
    required num? armCm,
    required num? thighCm,
    required String? notes,
    required Author? recordedBy,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// The caller recorded the entry and has write access.
    required bool canEdit,
  }) = _Measurement;
  
  factory Measurement.fromJson(Map<String, Object?> json) => _$MeasurementFromJson(json);
}
