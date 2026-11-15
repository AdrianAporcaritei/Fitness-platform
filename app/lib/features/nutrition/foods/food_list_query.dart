import 'package:flutter/foundation.dart';

import '../../../core/api/generated/export.dart';

/// Search, scope and page of the food list. [page] is zero-based. [clientId]
/// makes a coach also see that client's foods.
@immutable
class FoodListQuery {
  const FoodListQuery({
    this.search = '',
    this.page = 0,
    this.clientId,
    this.scope = FoodListScope.all,
  });

  /// The coach's food list: `q`, `scope` (`mine` or `library`) and `page`
  /// (one-based) are in the URL.
  factory FoodListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    return FoodListQuery(
      search: params['q'] ?? '',
      page: page != null && page > 1 ? page - 1 : 0,
      scope: switch (params['scope']) {
        'mine' => FoodListScope.mine,
        'library' => FoodListScope.valueLibrary,
        _ => FoodListScope.all,
      },
    );
  }

  static const pageSize = 20;

  final String search;
  final int page;
  final String? clientId;
  final FoodListScope scope;

  bool get hasSearch => search.trim().isNotEmpty;

  /// The URL parameters; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (search.isNotEmpty) 'q': search,
    if (scope == FoodListScope.mine) 'scope': 'mine',
    if (scope == FoodListScope.valueLibrary) 'scope': 'library',
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search starts again at the first page.
  FoodListQuery withSearch(String value) =>
      FoodListQuery(search: value, clientId: clientId, scope: scope);

  /// A new scope starts again at the first page.
  FoodListQuery withScope(FoodListScope value) =>
      FoodListQuery(search: search, clientId: clientId, scope: value);

  FoodListQuery withPage(int value) => FoodListQuery(
    search: search,
    page: value,
    clientId: clientId,
    scope: scope,
  );

  @override
  bool operator ==(Object other) =>
      other is FoodListQuery &&
      other.search == search &&
      other.page == page &&
      other.clientId == clientId &&
      other.scope == scope;

  @override
  int get hashCode => Object.hash(search, page, clientId, scope);

  @override
  String toString() => 'FoodListQuery($search, $page, $clientId, $scope)';
}
