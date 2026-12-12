// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_clients.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardClients _$DashboardClientsFromJson(Map<String, dynamic> json) =>
    _DashboardClients(
      active: (json['active'] as num).toInt(),
      paused: (json['paused'] as num).toInt(),
      invited: (json['invited'] as num).toInt(),
    );

Map<String, dynamic> _$DashboardClientsToJson(_DashboardClients instance) =>
    <String, dynamic>{
      'active': instance.active,
      'paused': instance.paused,
      'invited': instance.invited,
    };
