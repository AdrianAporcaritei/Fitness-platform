// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'diary_notes_request.freezed.dart';
part 'diary_notes_request.g.dart';

@Freezed()
abstract class DiaryNotesRequest with _$DiaryNotesRequest {
  const factory DiaryNotesRequest({
    /// Trimmed; blank or null clears the notes.
    required String? notes,
  }) = _DiaryNotesRequest;
  
  factory DiaryNotesRequest.fromJson(Map<String, Object?> json) => _$DiaryNotesRequestFromJson(json);
}
