// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'health_note_type.dart';

part 'save_health_note_request.freezed.dart';
part 'save_health_note_request.g.dart';

@Freezed()
abstract class SaveHealthNoteRequest with _$SaveHealthNoteRequest {
  const factory SaveHealthNoteRequest({
    required HealthNoteType type,

    /// Trimmed; must not be blank.
    required String description,

    /// Must not be in the future (today in the client's own timezone).
    DateTime? sinceDate,
  }) = _SaveHealthNoteRequest;
  
  factory SaveHealthNoteRequest.fromJson(Map<String, Object?> json) => _$SaveHealthNoteRequestFromJson(json);
}
