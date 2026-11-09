// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measurement.dart';

part 'measurement_list.freezed.dart';
part 'measurement_list.g.dart';

@Freezed()
abstract class MeasurementList with _$MeasurementList {
  const factory MeasurementList({
    required List<Measurement> items,
  }) = _MeasurementList;
  
  factory MeasurementList.fromJson(Map<String, Object?> json) => _$MeasurementListFromJson(json);
}
