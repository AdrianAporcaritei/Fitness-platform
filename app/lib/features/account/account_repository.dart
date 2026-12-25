import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';

/// The signed-in user's own account. Failures are thrown as [ApiError].
/// What changes the user itself goes through [AuthController.updateMe]; after
/// the other calls the caller reloads the user.
class AccountRepository {
  AccountRepository(this._api, this._refreshToken);

  final ApiClient _api;
  final Future<String> Function() _refreshToken;

  /// Keeps this session and signs out every other one.
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    final refreshToken = await _refreshToken();
    await apiCall(
      () => _api.openapi.changePassword(
        body: ChangePasswordRequest(
          currentPassword: current,
          newPassword: next,
          refreshToken: refreshToken,
        ),
      ),
    );
  }

  /// Sends a confirmation link to [newEmail]; the current email stays in use
  /// until it is opened.
  Future<void> requestEmailChange({
    required String newEmail,
    required String currentPassword,
  }) => apiCall(
    () => _api.openapi.requestEmailChange(
      body: ChangeEmailRequest(
        newEmail: newEmail,
        currentPassword: currentPassword,
      ),
    ),
  );

  Future<void> resendEmailChange() =>
      apiCall(() => _api.openapi.resendEmailChange());

  Future<void> cancelEmailChange() =>
      apiCall(() => _api.openapi.cancelEmailChange());
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(
    ref.watch(apiProvider),
    () => ref.read(authControllerProvider.notifier).currentRefreshToken(),
  ),
);
