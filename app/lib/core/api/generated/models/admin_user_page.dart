// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'admin_user.dart';

part 'admin_user_page.freezed.dart';
part 'admin_user_page.g.dart';

@Freezed()
abstract class AdminUserPage with _$AdminUserPage {
  const factory AdminUserPage({
    required List<AdminUser> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _AdminUserPage;
  
  factory AdminUserPage.fromJson(Map<String, Object?> json) => _$AdminUserPageFromJson(json);
}
