// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'task.dart';

part 'task_page.freezed.dart';
part 'task_page.g.dart';

@Freezed()
abstract class TaskPage with _$TaskPage {
  const factory TaskPage({
    required List<Task> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _TaskPage;
  
  factory TaskPage.fromJson(Map<String, Object?> json) => _$TaskPageFromJson(json);
}
