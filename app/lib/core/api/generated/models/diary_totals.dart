// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'nutrients.dart';

part 'diary_totals.freezed.dart';
part 'diary_totals.g.dart';

@Freezed()
abstract class DiaryTotals with _$DiaryTotals {
  const factory DiaryTotals({
    /// Non-removed items of ticked meals on the date plus the extras.
    required Nutrients eaten,

    /// The plan day totals; null without a plan day.
    required Nutrients? planned,
  }) = _DiaryTotals;
  
  factory DiaryTotals.fromJson(Map<String, Object?> json) => _$DiaryTotalsFromJson(json);
}
