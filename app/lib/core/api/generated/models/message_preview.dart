// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'message_preview.freezed.dart';
part 'message_preview.g.dart';

@Freezed()
abstract class MessagePreview with _$MessagePreview {
  const factory MessagePreview({
    required String body,
    required DateTime sentAt,
    required bool mine,
  }) = _MessagePreview;
  
  factory MessagePreview.fromJson(Map<String, Object?> json) => _$MessagePreviewFromJson(json);
}
