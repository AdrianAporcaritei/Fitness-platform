// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'last_time_set.dart';

part 'last_time.freezed.dart';
part 'last_time.g.dart';

@Freezed()
abstract class LastTime with _$LastTime {
  const factory LastTime({
    required DateTime date,
    required List<LastTimeSet> sets,
  }) = _LastTime;
  
  factory LastTime.fromJson(Map<String, Object?> json) => _$LastTimeFromJson(json);
}
