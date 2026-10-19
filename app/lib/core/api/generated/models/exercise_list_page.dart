// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'exercise_list_item.dart';

part 'exercise_list_page.freezed.dart';
part 'exercise_list_page.g.dart';

@Freezed()
abstract class ExerciseListPage with _$ExerciseListPage {
  const factory ExerciseListPage({
    required List<ExerciseListItem> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _ExerciseListPage;
  
  factory ExerciseListPage.fromJson(Map<String, Object?> json) => _$ExerciseListPageFromJson(json);
}
