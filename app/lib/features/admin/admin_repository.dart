import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import 'admin_user_query.dart';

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

  /// Permanent. [password] is the admin's own.
  Future<void> deleteClient(String id, String password) => apiCall(
    () => _api.openapi.deleteClientAccount(
      id: id,
      body: DeleteAccountRequest(password: password),
    ),
  );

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

  /// The admin's own two-factor login.
  Future<TwoFactorStatus> twoFactor() =>
      apiCall(() => _api.openapi.getTwoFactor());

  /// Creates a key, which applies only after [confirmTwoFactor]. The answer
  /// holds the key: never log it.
  Future<TwoFactorSetup> setUpTwoFactor(String password) => apiCall(
    () => _api.openapi.setUpTwoFactor(
      body: TwoFactorSetupRequest(password: password),
    ),
  );

  /// Turns it on with the first code and signs out every session but the one
  /// of [refreshToken]. Returns the backup codes, shown only this once.
  Future<List<String>> confirmTwoFactor({
    required String code,
    required String refreshToken,
  }) async {
    final list = await apiCall(
      () => _api.openapi.confirmTwoFactor(
        body: TwoFactorConfirmRequest(code: code, refreshToken: refreshToken),
      ),
    );
    return list.backupCodes;
  }

  /// Replaces every backup code; the new ones are shown only this once.
  Future<List<String>> replaceBackupCodes({
    required String password,
    required String code,
  }) async {
    final list = await apiCall(
      () => _api.openapi.replaceBackupCodes(
        body: TwoFactorActionRequest(password: password, code: code),
      ),
    );
    return list.backupCodes;
  }

  Future<void> disableTwoFactor({
    required String password,
    required String code,
  }) => apiCall(
    () => _api.openapi.disableTwoFactor(
      body: TwoFactorActionRequest(password: password, code: code),
    ),
  );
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

/// Whether the admin's two-factor login is on. No automatic retry: the
/// Security page shows a Retry button and the overview does without it.
final adminTwoFactorProvider = FutureProvider.autoDispose<TwoFactorStatus>(
  (ref) => ref.watch(adminRepositoryProvider).twoFactor(),
  retry: (_, _) => null,
);

/// One page of the coach or client list. No automatic retry: the page shows
/// the error and a Retry button instead.
final adminUsersProvider = FutureProvider.autoDispose
    .family<AdminUserPage, (AdminUserRole, AdminUserQuery)>((ref, key) {
      final (role, query) = key;
      return ref
          .watch(adminRepositoryProvider)
          .users(
            role,
            search: query.search,
            status: query.status,
            page: query.page,
          );
    }, retry: (_, _) => null);

/// One account. Shared by the account page and the sidebar highlight.
class AdminAccount extends AsyncNotifier<AdminUser> {
  AdminAccount(this.id);

  final String id;

  @override
  Future<AdminUser> build() => ref.watch(adminRepositoryProvider).user(id);

  /// Shows the account an action returned, without loading it again.
  void replace(AdminUser user) => state = AsyncData(user);
}

final adminUserProvider = AsyncNotifierProvider.autoDispose
    .family<AdminAccount, AdminUser, String>(
      AdminAccount.new,
      retry: (_, _) => null,
    );
