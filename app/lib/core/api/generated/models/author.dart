// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author_role.dart';

part 'author.freezed.dart';
part 'author.g.dart';

/// Who wrote an entry. Entries whose author deleted their account carry null instead.
@Freezed()
abstract class Author with _$Author {
  const factory Author({
    required String id,
    required String firstName,
    required String lastName,
    required AuthorRole role,
    String? avatar,
  }) = _Author;
  
  factory Author.fromJson(Map<String, Object?> json) => _$AuthorFromJson(json);
}
