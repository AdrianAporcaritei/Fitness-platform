// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'overview_extras.freezed.dart';
part 'overview_extras.g.dart';

/// The day's diary extras. Zero on a day without a plan.
@Freezed()
abstract class OverviewExtras with _$OverviewExtras {
  const factory OverviewExtras({
    required int count,
    required num kcal,
  }) = _OverviewExtras;
  
  factory OverviewExtras.fromJson(Map<String, Object?> json) => _$OverviewExtrasFromJson(json);
}
