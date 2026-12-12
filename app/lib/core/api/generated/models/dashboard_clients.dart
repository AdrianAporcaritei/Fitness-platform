// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_clients.freezed.dart';
part 'dashboard_clients.g.dart';

@Freezed()
abstract class DashboardClients with _$DashboardClients {
  const factory DashboardClients({
    required int active,
    required int paused,

    /// All PENDING invitations of the coach, expired ones included.
    required int invited,
  }) = _DashboardClients;
  
  factory DashboardClients.fromJson(Map<String, Object?> json) => _$DashboardClientsFromJson(json);
}
