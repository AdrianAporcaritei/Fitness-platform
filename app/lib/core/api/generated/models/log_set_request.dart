// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'log_set_request.freezed.dart';
part 'log_set_request.g.dart';

@Freezed()
abstract class LogSetRequest with _$LogSetRequest {
  const factory LogSetRequest({
    required bool done,

    /// Required when done is true.
    int? actualReps,
    num? actualWeightKg,

    /// In steps of 0.5.
    num? actualRpe,
  }) = _LogSetRequest;
  
  factory LogSetRequest.fromJson(Map<String, Object?> json) => _$LogSetRequestFromJson(json);
}
