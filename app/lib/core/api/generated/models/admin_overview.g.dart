// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminOverview _$AdminOverviewFromJson(Map<String, dynamic> json) =>
    _AdminOverview(
      coaches: (json['coaches'] as num).toInt(),
      clients: (json['clients'] as num).toInt(),
      signupsLast7Days: (json['signupsLast7Days'] as num).toInt(),
      signupsLast30Days: (json['signupsLast30Days'] as num).toInt(),
      pending: (json['pending'] as num).toInt(),
      suspended: (json['suspended'] as num).toInt(),
      coachSignupEnabled: json['coachSignupEnabled'] as bool,
    );

Map<String, dynamic> _$AdminOverviewToJson(_AdminOverview instance) =>
    <String, dynamic>{
      'coaches': instance.coaches,
      'clients': instance.clients,
      'signupsLast7Days': instance.signupsLast7Days,
      'signupsLast30Days': instance.signupsLast30Days,
      'pending': instance.pending,
      'suspended': instance.suspended,
      'coachSignupEnabled': instance.coachSignupEnabled,
    };
