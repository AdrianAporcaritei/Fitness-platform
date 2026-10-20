// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_list_item.freezed.dart';
part 'workout_list_item.g.dart';

@Freezed()
abstract class WorkoutListItem with _$WorkoutListItem {
  const factory WorkoutListItem({
    required String id,
    required String name,
    required int exerciseCount,
    required DateTime updatedAt,
  }) = _WorkoutListItem;
  
  factory WorkoutListItem.fromJson(Map<String, Object?> json) => _$WorkoutListItemFromJson(json);
}
