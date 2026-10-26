import 'package:flutter/foundation.dart';

/// Search and page of the workout library. Lives in the URL
/// (`/coach/workouts/library?q=push&page=2`) so back, refresh and links keep
/// it. [page] is zero-based; the URL shows it one-based.
@immutable
class WorkoutListQuery {
  const WorkoutListQuery({this.search = '', this.page = 0});

  factory WorkoutListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    return WorkoutListQuery(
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
  WorkoutListQuery withSearch(String value) => WorkoutListQuery(search: value);

  WorkoutListQuery withPage(int value) =>
      WorkoutListQuery(search: search, page: value);

  @override
  bool operator ==(Object other) =>
      other is WorkoutListQuery && other.search == search && other.page == page;

  @override
  int get hashCode => Object.hash(search, page);

  @override
  String toString() => 'WorkoutListQuery($search, $page)';
}
