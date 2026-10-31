// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'workout_list_item.dart';

part 'workout_list_page.freezed.dart';
part 'workout_list_page.g.dart';

@Freezed()
abstract class WorkoutListPage with _$WorkoutListPage {
  const factory WorkoutListPage({
    required List<WorkoutListItem> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _WorkoutListPage;
  
  factory WorkoutListPage.fromJson(Map<String, Object?> json) => _$WorkoutListPageFromJson(json);
}
