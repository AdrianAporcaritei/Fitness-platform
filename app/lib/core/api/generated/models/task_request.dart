// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_request.freezed.dart';
part 'task_request.g.dart';

@Freezed()
abstract class TaskRequest with _$TaskRequest {
  const factory TaskRequest({
    /// Trimmed; 1-200 characters after trimming.
    required String title,

    /// Trimmed; empty means none.
    String? description,

    /// When set or changed, not before the client's today in their time zone.
    DateTime? dueDate,
  }) = _TaskRequest;
  
  factory TaskRequest.fromJson(Map<String, Object?> json) => _$TaskRequestFromJson(json);
}
