import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/admin/admin_user_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('URL round trip', () {
    const query = AdminUserQuery(
      search: 'ana',
      status: AdminUserStatus.suspended,
      page: 2,
    );
    expect(query.toQueryParameters(), {
      'q': 'ana',
      'status': 'suspended',
      'page': '3',
    });
    final uri = Uri(
      path: '/admin/coaches',
      queryParameters: query.toQueryParameters(),
    );
    expect(AdminUserQuery.fromUri(uri), query);
  });

  test('defaults are left out of the URL', () {
    const query = AdminUserQuery();
    expect(query.toQueryParameters(), isEmpty);
    expect(query.hasFilters, isFalse);
    expect(AdminUserQuery.fromUri(Uri.parse('/admin/clients')), query);
  });

  test('unknown status and page are ignored', () {
    for (final location in [
      '/admin/coaches?status=deleted&page=x',
      r'/admin/coaches?status=$unknown&page=0',
      '/admin/coaches?page=-3',
    ]) {
      expect(
        AdminUserQuery.fromUri(Uri.parse(location)),
        const AdminUserQuery(),
        reason: location,
      );
    }
  });

  test('a new search or status resets the page', () {
    const query = AdminUserQuery(
      search: 'ana',
      status: AdminUserStatus.active,
      page: 4,
    );
    expect(
      query.withSearch('ion'),
      const AdminUserQuery(search: 'ion', status: AdminUserStatus.active),
    );
    expect(
      query.withStatus(AdminUserStatus.pending),
      const AdminUserQuery(search: 'ana', status: AdminUserStatus.pending),
    );
    expect(query.withStatus(null), const AdminUserQuery(search: 'ana'));
    expect(query.withPage(1).page, 1);
    expect(query.withPage(1).search, 'ana');
  });
}
