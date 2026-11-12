// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'measurement_request.freezed.dart';
part 'measurement_request.g.dart';

/// At least one of the ten values must be set. Rounded server-side (weight 2 decimals, others 1).
///
@Freezed()
abstract class MeasurementRequest with _$MeasurementRequest {
  const factory MeasurementRequest({
    /// Not after the client's today.
    required DateTime measuredOn,
    num? weightKg,
    num? bodyFatPct,
    num? fatMassKg,
    num? musclePct,
    num? muscleMassKg,
    num? waistCm,
    num? hipsCm,
    num? chestCm,
    num? armCm,
    num? thighCm,

    /// Trimmed; blank is stored as null.
    String? notes,
  }) = _MeasurementRequest;
  
  factory MeasurementRequest.fromJson(Map<String, Object?> json) => _$MeasurementRequestFromJson(json);
}
