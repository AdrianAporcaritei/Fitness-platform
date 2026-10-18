// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_health_note_active_request.freezed.dart';
part 'change_health_note_active_request.g.dart';

@Freezed()
abstract class ChangeHealthNoteActiveRequest with _$ChangeHealthNoteActiveRequest {
  const factory ChangeHealthNoteActiveRequest({
    required bool active,
  }) = _ChangeHealthNoteActiveRequest;
  
  factory ChangeHealthNoteActiveRequest.fromJson(Map<String, Object?> json) => _$ChangeHealthNoteActiveRequestFromJson(json);
}
