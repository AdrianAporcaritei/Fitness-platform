// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'diary_day_summary.dart';

part 'diary_range.freezed.dart';
part 'diary_range.g.dart';

@Freezed()
abstract class DiaryRange with _$DiaryRange {
  const factory DiaryRange({
    required DateTime from,
    required DateTime to,

    /// Only dates with a diary row or a ticked meal, ascending.
    required List<DiaryDaySummary> days,
  }) = _DiaryRange;
  
  factory DiaryRange.fromJson(Map<String, Object?> json) => _$DiaryRangeFromJson(json);
}
