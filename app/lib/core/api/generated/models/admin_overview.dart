// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_overview.freezed.dart';
part 'admin_overview.g.dart';

@Freezed()
abstract class AdminOverview with _$AdminOverview {
  const factory AdminOverview({
    required int coaches,
    required int clients,
    required int signupsLast7Days,
    required int signupsLast30Days,
    required int pending,
    required int suspended,
    required bool coachSignupEnabled,
  }) = _AdminOverview;
  
  factory AdminOverview.fromJson(Map<String, Object?> json) => _$AdminOverviewFromJson(json);
}
