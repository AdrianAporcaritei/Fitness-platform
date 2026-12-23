import 'package:flutter/foundation.dart';

import '../../core/api/generated/export.dart';

/// Search, status filter and page of an admin account list. Lives in the URL
/// (`/admin/coaches?q=ana&status=suspended&page=2`) so back, refresh and links
/// keep it. [page] is zero-based; the URL shows it one-based.
@immutable
class AdminUserQuery {
  const AdminUserQuery({this.search = '', this.status, this.page = 0});

  factory AdminUserQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final status = params['status'];
    final page = int.tryParse(params['page'] ?? '');
    return AdminUserQuery(
      search: params['q'] ?? '',
      status: AdminUserStatus.$valuesDefined
          .where((s) => s.name == status)
          .firstOrNull,
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  final String search;
  final AdminUserStatus? status;
  final int page;

  bool get hasFilters => search.trim().isNotEmpty || status != null;

  /// The query parameters for the URL; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (search.isNotEmpty) 'q': search,
    if (status != null) 'status': status!.name,
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search or filter starts again at the first page.
  AdminUserQuery withSearch(String value) =>
      AdminUserQuery(search: value, status: status);

  AdminUserQuery withStatus(AdminUserStatus? value) =>
      AdminUserQuery(search: search, status: value);

  AdminUserQuery withPage(int value) =>
      AdminUserQuery(search: search, status: status, page: value);

  @override
  bool operator ==(Object other) =>
      other is AdminUserQuery &&
      other.search == search &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode => Object.hash(search, status, page);

  @override
  String toString() => 'AdminUserQuery($search, $status, $page)';
}
