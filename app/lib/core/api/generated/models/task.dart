// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'task_status.dart';

part 'task.freezed.dart';
part 'task.g.dart';

/// A one-off to-do a coach gave a client.
@Freezed()
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String? description,
    required DateTime? dueDate,
    required TaskStatus status,

    /// OPEN and the due day is before the client's today in their time zone.
    required bool overdue,

    /// Set only while DONE.
    required DateTime? completedAt,
    required DateTime createdAt,
    required Author coach,

    /// For a coach, their own OPEN task with an ACTIVE relationship (may edit and cancel). For the client, may tick or undo now.
    ///
    required bool editable,
  }) = _Task;
  
  factory Task.fromJson(Map<String, Object?> json) => _$TaskFromJson(json);
}
