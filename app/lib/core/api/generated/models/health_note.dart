// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'health_note_type.dart';

part 'health_note.freezed.dart';
part 'health_note.g.dart';

@Freezed()
abstract class HealthNote with _$HealthNote {
  const factory HealthNote({
    required String id,
    required HealthNoteType type,
    required String description,
    required DateTime? sinceDate,
    required bool active,
    required Author? createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// The caller is the author and has write access.
    required bool canEdit,

    /// The caller has write access.
    required bool canChangeStatus,
  }) = _HealthNote;
  
  factory HealthNote.fromJson(Map<String, Object?> json) => _$HealthNoteFromJson(json);
}
