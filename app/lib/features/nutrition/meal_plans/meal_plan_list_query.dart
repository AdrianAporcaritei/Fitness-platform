import 'package:flutter/foundation.dart';

/// Search and page of the coach's meal-plan list. [page] is zero-based.
@immutable
class MealPlanListQuery {
  const MealPlanListQuery({this.search = '', this.page = 0});

  /// The list in the URL: `q` and `page` (one-based).
  factory MealPlanListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    return MealPlanListQuery(
      search: params['q'] ?? '',
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  static const pageSize = 20;

  final String search;
  final int page;

  bool get hasSearch => search.trim().isNotEmpty;

  /// The URL parameters; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (search.isNotEmpty) 'q': search,
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search starts again at the first page.
  MealPlanListQuery withSearch(String value) =>
      MealPlanListQuery(search: value);

  MealPlanListQuery withPage(int value) =>
      MealPlanListQuery(search: search, page: value);

  @override
  bool operator ==(Object other) =>
      other is MealPlanListQuery &&
      other.search == search &&
      other.page == page;

  @override
  int get hashCode => Object.hash(search, page);

  @override
  String toString() => 'MealPlanListQuery($search, $page)';
}
