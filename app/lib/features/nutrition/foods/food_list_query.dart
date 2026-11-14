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

  static const pageSize = 20;

  final String search;
  final int page;
  final String? clientId;
  final FoodListScope scope;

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
