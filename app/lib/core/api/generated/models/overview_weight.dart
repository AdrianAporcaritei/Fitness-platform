// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'overview_weight.freezed.dart';
part 'overview_weight.g.dart';

@Freezed()
abstract class OverviewWeight with _$OverviewWeight {
  const factory OverviewWeight({
    required num kg,
    required DateTime measuredOn,

    /// Against the latest weigh-in at least 30 days before `measuredOn`; null when there is none.
    required num? changeKg,

    /// Date of the weigh-in `changeKg` compares against.
    required DateTime? comparedOn,
  }) = _OverviewWeight;
  
  factory OverviewWeight.fromJson(Map<String, Object?> json) => _$OverviewWeightFromJson(json);
}
