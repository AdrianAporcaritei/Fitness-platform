// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_summary_relationship_status.dart';

part 'client_summary.freezed.dart';
part 'client_summary.g.dart';

@Freezed()
abstract class ClientSummary with _$ClientSummary {
  const factory ClientSummary({
    required String id,
    required String firstName,
    required String lastName,
    required String email,

    /// The caller coach's relationship; null when the caller is the client.
    required ClientSummaryRelationshipStatus? relationshipStatus,
    required bool canWrite,
    String? avatar,
  }) = _ClientSummary;
  
  factory ClientSummary.fromJson(Map<String, Object?> json) => _$ClientSummaryFromJson(json);
}
