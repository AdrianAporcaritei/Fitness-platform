// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_target.freezed.dart';
part 'day_target.g.dart';

@Freezed()
abstract class DayTarget with _$DayTarget {
  const factory DayTarget({
    required int kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
  }) = _DayTarget;
  
  factory DayTarget.fromJson(Map<String, Object?> json) => _$DayTargetFromJson(json);
}
