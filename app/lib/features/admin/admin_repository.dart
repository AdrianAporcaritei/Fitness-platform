import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';

/// The admin area: account data and the coach signup switch, never anyone's
/// content. Failures are thrown as [ApiError].
class AdminRepository {
  AdminRepository(this._api);

  final ApiClient _api;

  Future<AdminOverview> overview() =>
      apiCall(() => _api.openapi.getAdminOverview());

  /// One page of coach or client accounts, newest first.
  Future<AdminUserPage> users(
    AdminUserRole role, {
    String search = '',
    AdminUserStatus? status,
    int page = 0,
  }) {
    final text = search.trim();
    return apiCall(
      () => _api.openapi.listAdminUsers(
        role: role,
        q: text.isEmpty ? null : text,
        status: status,
        page: page,
      ),
    );
  }

  Future<AdminUser> user(String id) =>
      apiCall(() => _api.openapi.getAdminUser(id: id));

  Future<AdminUser> suspend(String id) =>
      apiCall(() => _api.openapi.suspendUser(id: id));

  Future<AdminUser> reactivate(String id) =>
      apiCall(() => _api.openapi.reactivateUser(id: id));

  Future<void> resendVerification(String id) =>
      apiCall(() => _api.openapi.resendUserVerification(id: id));

  /// Opens or closes coach signup; returns the value that now applies.
  Future<bool> setCoachSignup(bool enabled) async {
    final setting = await apiCall(
      () => _api.openapi.setCoachSignup(
        body: CoachSignupSetting(enabled: enabled),
      ),
    );
    return setting.enabled;
  }
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiProvider)),
);

/// Loaded each time the overview opens. No automatic retry: the page shows
/// the error and a Retry button instead.
final adminOverviewProvider = FutureProvider.autoDispose<AdminOverview>(
  (ref) => ref.watch(adminRepositoryProvider).overview(),
  retry: (_, _) => null,
);
