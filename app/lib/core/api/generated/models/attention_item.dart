// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attention_item_kind.dart';
import 'attention_reason.dart';

part 'attention_item.freezed.dart';
part 'attention_item.g.dart';

@Freezed()
abstract class AttentionItem with _$AttentionItem {
  const factory AttentionItem({
    required AttentionItemKind kind,

    /// The client's user id, or the invitation id.
    required String id,

    /// The client's full name; for an invitation its label, else the email.
    required String name,
    required List<AttentionReason> reasons,

    /// Null for an invitation.
    String? avatar,
  }) = _AttentionItem;
  
  factory AttentionItem.fromJson(Map<String, Object?> json) => _$AttentionItemFromJson(json);
}
