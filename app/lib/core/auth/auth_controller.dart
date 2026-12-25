import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/generated/export.dart';
import '../errors/api_error.dart';
import '../locale/locale_controller.dart';
import '../time.dart';
import 'auth_state.dart';
import 'session.dart';
import 'token_store.dart';

export 'auth_state.dart';
export 'session.dart';

/// Owns the session: the [AuthState] the router listens to, plus the
/// in-memory [Session] (access token) beside it. Every API failure surfaces
/// as an [ApiError].
class AuthController extends Notifier<AuthState> {
  static const refreshThreshold = Duration(seconds: 60);

  Session? _session;

  Session? get session => _session;

  @override
  AuthState build() => const AuthUnknown();

  OpenapiClient get _api => ref.read(apiProvider).openapi;
  TokenStore get _store => ref.read(tokenStoreProvider);
  DateTime _now() => ref.read(nowProvider)().toUtc();

  /// Resolves the start-up state from the stored refresh token. A network or
  /// server failure keeps the token and yields `AuthUnknown(unreachable)`;
  /// call again to retry.
  Future<void> start() async {
    if (_session != null) return;
    final stored = await _store.read();
    if (stored == null) {
      state = const SignedOut();
      return;
    }
    if (!stored.expiresAt.isAfter(_now())) {
      await _store.clear();
      state = const SignedOut();
      return;
    }
    final TokenResponse response;
    try {
      response = await ref
          .read(refreshCoordinatorProvider)
          .refresh(stored.token);
    } on ApiError catch (e) {
      final reason = _terminalReason(e);
      if (reason == null) {
        state = const AuthUnknown(unreachable: true);
        return;
      }
      await _store.clear();
      state = SignedOut(
        reason: reason == SignedOutReason.suspended ? reason : null,
      );
      return;
    } catch (_) {
      // Unparseable response or similar: never sign out on it.
      state = const AuthUnknown(unreachable: true);
      return;
    }
    _install(response); // the coordinator already persisted it
  }

  /// Leaves the state unchanged on failure (pages show the error). [code]: the
  /// two-factor code, once the server answered `TWO_FACTOR_REQUIRED`.
  Future<void> login(String email, String password, {String? code}) async {
    final response = await apiCall(
      () => _api.login(
        body: LoginRequest(email: email, password: password, code: code),
      ),
    );
    await applySession(response);
  }

  Future<void> registerCoach(RegisterCoachRequest request) async {
    await applySession(await apiCall(() => _api.registerCoach(body: request)));
  }

  Future<void> registerClient(RegisterClientRequest request) async {
    await applySession(await apiCall(() => _api.registerClient(body: request)));
  }

  /// [code]: as in [login].
  Future<void> confirmPasswordReset(
    String token,
    String newPassword, {
    String? code,
  }) async {
    final response = await apiCall(
      () => _api.confirmPasswordReset(
        body: PasswordResetConfirmRequest(
          token: token,
          newPassword: newPassword,
          code: code,
        ),
      ),
    );
    await applySession(response);
  }

  /// Access token in memory, refresh token persisted, user locale applied when
  /// entering SignedIn (new sign-in or different user),
  /// `SignedIn(user)`.
  Future<void> applySession(TokenResponse response) async {
    _install(response);
    try {
      await _store.write(response.refreshToken, response.refreshTokenExpiresAt);
    } catch (_) {
      // Unwritable storage: the session still works in this tab; a reload
      // will ask for sign-in again.
    }
  }

  /// [user]: instead of the one in [response].
  void _install(TokenResponse response, {UserResponse? user}) {
    final previous = state;
    final installed = user ?? response.user;
    _session = Session.from(response).withUser(installed);
    // The account language applies when entering SignedIn (or switching
    // user), not on routine refreshes: those would undo a manual choice.
    final entering = previous is! SignedIn || previous.user.id != installed.id;
    final locale = installed.locale.json;
    if (entering && locale != null) {
      ref.read(localeControllerProvider.notifier).applyUserLocale(locale);
    }
    state = SignedIn(installed);
  }

  /// The access token to send, refreshed first when it expires within
  /// [refreshThreshold]. `null` when signed out (or the refresh was rejected,
  /// which signs out). Throws [ApiError] (e.g. `NETWORK`) with the session
  /// kept.
  Future<String?> validAccessToken() async {
    final current = _session;
    if (current == null) return null;
    final remaining = current.accessTokenExpiresAt.difference(_now());
    if (remaining > refreshThreshold) return current.accessToken;
    return _refresh(current);
  }

  /// The refresh token of this session, for a request that closes every other
  /// one. An access token about to expire is renewed first, so that the
  /// request itself does not replace the token it carries. Even if one is
  /// replaced meanwhile, the server still knows it as part of this session.
  Future<String> currentRefreshToken() async {
    await validAccessToken();
    final current = _session;
    // Signed out meanwhile: the router is already leaving for sign-in.
    if (current == null) {
      throw const ApiError(status: 401, code: 'UNAUTHORIZED');
    }
    return current.refreshToken;
  }

  /// After a 401 for [rejectedAccessToken]: the current token if another
  /// call already replaced it, else a refreshed one. `null` → signed out.
  Future<String?> refreshAfterUnauthorized(String rejectedAccessToken) async {
    final current = _session;
    if (current == null) return null;
    if (current.accessToken != rejectedAccessToken) return current.accessToken;
    return _refresh(current);
  }

  Future<String?> _refresh(Session used) async {
    final TokenResponse response;
    try {
      response = await ref
          .read(refreshCoordinatorProvider)
          .refresh(used.refreshToken);
    } on ApiError catch (e) {
      final reason = _terminalReason(e);
      if (reason == null) rethrow;
      // Only end the session this refresh belonged to (several callers may
      // share one failed refresh; a newer login must survive it).
      // By token: the object is replaced when the user is.
      if (_session?.refreshToken == used.refreshToken) {
        await _endLocally(reason);
      }
      return _session?.accessToken;
    }

    final current = _session;
    if (current != null && current.refreshToken == used.refreshToken) {
      // A user replaced meanwhile is newer than the one in the response,
      // which may be from before that change.
      _install(
        response,
        user: identical(current.user, used.user) ? null : current.user,
      );
      return response.accessToken;
    }
    // Another caller sharing this refresh already installed it.
    if (current != null && current.refreshToken == response.refreshToken) {
      return current.accessToken;
    }
    // Signed out or replaced while refreshing: the coordinator persisted a
    // token that no longer matches memory, so put the store back in line.
    if (current == null) {
      await _store.clear();
    } else {
      await _store.write(current.refreshToken, current.refreshTokenExpiresAt);
    }
    return current?.accessToken;
  }

  /// Refreshes now, after something that may have revoked this session on the
  /// server (a confirmed email change). Ends it only on a terminal answer and
  /// keeps it otherwise. Never throws.
  Future<void> recheckSession() async {
    final current = _session;
    if (current == null) return;
    try {
      await _refresh(current);
    } catch (_) {
      // Transient: the next request finds out.
    }
  }

  /// `GET /me` and replace the user (e.g. after email verification).
  Future<void> reloadUser() async =>
      _replaceUser(await apiCall(() => _api.getMe()));

  /// `PATCH /me` and replace the user with the answer.
  Future<void> updateMe(UpdateMeRequest request) async =>
      _replaceUser(await apiCall(() => _api.updateMe(body: request)));

  /// `DELETE /me/email-change`. The answer says that nothing is pending any
  /// more, so the user is not loaded again: that could fail on its own.
  Future<void> cancelEmailChange() async {
    await apiCall(() => _api.cancelEmailChange());
    final user = _session?.user;
    if (user != null) _replaceUser(user.copyWith(pendingEmail: null));
  }

  /// Records the accepted legal texts; the router then leaves `/consent`.
  Future<void> acceptConsents(LegalConsent consent) async =>
      _replaceUser(await apiCall(() => _api.acceptConsents(body: consent)));

  /// Ignored when signed out, or signed in as someone else, by now.
  void _replaceUser(UserResponse user) {
    final current = _session;
    if (current == null || current.user.id != user.id) return;
    _session = current.withUser(user);
    state = SignedIn(user);
  }

  /// Signs out locally (memory, store, state), then revokes the refresh
  /// token on the server best-effort. Never throws.
  Future<void> logout({SignedOutReason? reason}) async {
    final token = _session?.refreshToken ?? (await _store.read())?.token;
    await _endLocally(reason);
    if (token == null) return;
    try {
      await apiCall(
        () => _api.logout(body: LogoutRequest(refreshToken: token)),
      );
    } catch (_) {
      // Best effort: the local sign-out already happened.
    }
  }

  /// Signs out after `DELETE /me`. No `/auth/logout`: the server already
  /// dropped the account and its tokens.
  Future<void> endAfterAccountDeletion() =>
      _endLocally(SignedOutReason.accountDeleted);

  Future<void> _endLocally(SignedOutReason? reason) async {
    _session = null;
    await _store.clear();
    state = SignedOut(reason: reason);
  }

  /// `null` → transient (network/server/unparseable), keep the session.
  static SignedOutReason? _terminalReason(ApiError e) {
    switch (e.code) {
      case 'ACCOUNT_SUSPENDED':
        return SignedOutReason.suspended;
      case 'INVALID_REFRESH_TOKEN':
      case 'REFRESH_TOKEN_REUSED':
        return SignedOutReason.sessionEnded;
    }
    // INTERNAL_ERROR covers non-problem bodies (e.g. a proxy/CDN 403 page):
    // transient, never a reason to drop the stored token.
    if (e.code == 'INTERNAL_ERROR' || e.code == 'NETWORK') return null;
    if (e.status == 401 || e.status == 403) return SignedOutReason.sessionEnded;
    return null;
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
