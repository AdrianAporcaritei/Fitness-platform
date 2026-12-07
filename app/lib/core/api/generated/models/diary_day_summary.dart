// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'day_target.dart';
import 'nutrients.dart';

part 'diary_day_summary.freezed.dart';
part 'diary_day_summary.g.dart';

@Freezed()
abstract class DiaryDaySummary with _$DiaryDaySummary {
  const factory DiaryDaySummary({
    required DateTime date,
    required Nutrients eaten,
    required DayTarget? target,
  }) = _DiaryDaySummary;
  
  factory DiaryDaySummary.fromJson(Map<String, Object?> json) => _$DiaryDaySummaryFromJson(json);
}
