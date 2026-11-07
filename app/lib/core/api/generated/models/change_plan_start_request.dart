// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_plan_start_request.freezed.dart';
part 'change_plan_start_request.g.dart';

@Freezed()
abstract class ChangePlanStartRequest with _$ChangePlanStartRequest {
  const factory ChangePlanStartRequest({
    /// Must be a Monday.
    required DateTime startDate,
  }) = _ChangePlanStartRequest;
  
  factory ChangePlanStartRequest.fromJson(Map<String, Object?> json) => _$ChangePlanStartRequestFromJson(json);
}
