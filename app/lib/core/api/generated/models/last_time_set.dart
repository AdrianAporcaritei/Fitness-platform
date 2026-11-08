// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'last_time_set.freezed.dart';
part 'last_time_set.g.dart';

@Freezed()
abstract class LastTimeSet with _$LastTimeSet {
  const factory LastTimeSet({
    required int reps,
    required num? weightKg,
    required num? rpe,
  }) = _LastTimeSet;
  
  factory LastTimeSet.fromJson(Map<String, Object?> json) => _$LastTimeSetFromJson(json);
}
