// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminUserPage _$AdminUserPageFromJson(Map<String, dynamic> json) =>
    _AdminUserPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$AdminUserPageToJson(_AdminUserPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
    };
