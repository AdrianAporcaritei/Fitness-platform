// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_today_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientTodayResponse _$ClientTodayResponseFromJson(Map<String, dynamic> json) =>
    _ClientTodayResponse(
      inProgress: json['inProgress'] == null
          ? null
          : ClientWorkoutSummary.fromJson(
              json['inProgress'] as Map<String, dynamic>,
            ),
      today: (json['today'] as List<dynamic>)
          .map((e) => ClientWorkoutSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      missed: (json['missed'] as List<dynamic>)
          .map((e) => ClientWorkoutSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      canAct: json['canAct'] as bool,
    );

Map<String, dynamic> _$ClientTodayResponseToJson(
  _ClientTodayResponse instance,
) => <String, dynamic>{
  'inProgress': instance.inProgress?.toJson(),
  'today': instance.today.map((e) => e.toJson()).toList(),
  'missed': instance.missed.map((e) => e.toJson()).toList(),
  'canAct': instance.canAct,
};
