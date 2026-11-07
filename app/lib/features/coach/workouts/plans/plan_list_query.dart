import 'package:flutter/foundation.dart';

/// Search and page of the plan list. Lives in the URL
/// (`/coach/workouts/plans?q=strength&page=2`) so back, refresh and links keep
/// it. [page] is zero-based; the URL shows it one-based.
@immutable
class PlanListQuery {
  const PlanListQuery({this.search = '', this.page = 0});

  factory PlanListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    return PlanListQuery(
      search: params['q'] ?? '',
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  static const pageSize = 20;

  final String search;
  final int page;

  bool get hasFilters => search.trim().isNotEmpty;

  /// The query parameters for the URL; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (search.isNotEmpty) 'q': search,
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search starts again at the first page.
  PlanListQuery withSearch(String value) => PlanListQuery(search: value);

  PlanListQuery withPage(int value) =>
      PlanListQuery(search: search, page: value);

  @override
  bool operator ==(Object other) =>
      other is PlanListQuery && other.search == search && other.page == page;

  @override
  int get hashCode => Object.hash(search, page);

  @override
  String toString() => 'PlanListQuery($search, $page)';
}
