import 'package:flutter/foundation.dart';

/// Search and page of the plan list. Lives in the URL
/// (`/coach/workouts/plans?q=strength&page=2`) so back, refresh and links keep
/// it. [page] is zero-based; the URL shows it one-based.
@immutable
class PlanListQuery {
  const PlanListQuery({
    this.search = '',
    this.page = 0,
    this.clients = false,
    this.clientId,
  });

  factory PlanListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    final clients = params['kind'] == 'client';
    final clientId = params['client'];
    return PlanListQuery(
      search: params['q'] ?? '',
      page: page != null && page > 1 ? page - 1 : 0,
      clients: clients,
      clientId: clients && clientId != null && clientId.isNotEmpty
          ? clientId
          : null,
    );
  }

  static const pageSize = 20;

  final String search;
  final int page;

  /// Client plans instead of templates (`kind=client`).
  final bool clients;

  /// Only the plans of this client (`client=<id>`); client plans only.
  final String? clientId;

  bool get hasFilters => search.trim().isNotEmpty || clientId != null;

  /// The query parameters for the URL; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (clients) 'kind': 'client',
    if (clients && clientId != null) 'client': clientId!,
    if (search.isNotEmpty) 'q': search,
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search starts again at the first page.
  PlanListQuery withSearch(String value) =>
      PlanListQuery(search: value, clients: clients, clientId: clientId);

  PlanListQuery withPage(int value) => PlanListQuery(
    search: search,
    page: value,
    clients: clients,
    clientId: clientId,
  );

  /// Switching kind keeps the search; the client filter only applies to
  /// client plans.
  PlanListQuery withClients(bool value) =>
      PlanListQuery(search: search, clients: value);

  PlanListQuery withClient(String? id) =>
      PlanListQuery(search: search, clients: clients, clientId: id);

  @override
  bool operator ==(Object other) =>
      other is PlanListQuery &&
      other.search == search &&
      other.page == page &&
      other.clients == clients &&
      other.clientId == clientId;

  @override
  int get hashCode => Object.hash(search, page, clients, clientId);

  @override
  String toString() => 'PlanListQuery($search, $page, $clients, $clientId)';
}
