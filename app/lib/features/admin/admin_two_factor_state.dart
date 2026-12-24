import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/web/leave_warning.dart';

/// Keeps the admin on the Security page while a two-factor request runs or
/// backup codes are shown: leaving would close the dialog, and the codes
/// cannot be shown again. A route change does not ask the dialog's
/// `PopScope`, so the route's `onExit` asks this.
class TwoFactorHold {
  bool _active = false;
  bool _warnsOnTabClose = false;

  bool get active => _active;

  /// The browser asks before the tab is closed or reloaded.
  bool get warnsOnTabClose => _warnsOnTabClose;

  void set({required bool active, required bool warnOnTabClose}) {
    _active = active;
    if (warnOnTabClose == _warnsOnTabClose) return;
    _warnsOnTabClose = warnOnTabClose;
    setLeaveWarning(warnOnTabClose);
  }
}

final twoFactorHoldProvider = Provider<TwoFactorHold>((_) => TwoFactorHold());

/// The id of the signed-in user, or null. A two-factor request keeps the one it
/// was sent for: its answer may arrive after someone else signed in.
final signedInUserIdProvider = Provider<String?>(
  (ref) => ref.watch(
    authControllerProvider.select((a) => a is SignedIn ? a.user.id : null),
  ),
);

/// The ids of the users for whom the server may hold backup codes that never
/// reached them, because the answer with the codes was lost. The Security page
/// then advises that user to create new ones. Kept in this tab, also across
/// sign-ins, until codes are shown to that user or two-factor login is turned
/// off; the codes themselves are never here.
class BackupCodesUnseen extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void set(String? userId, bool unseen) {
    if (userId == null) return;
    state = unseen
        ? {...state, userId}
        : {
            for (final id in state)
              if (id != userId) id,
          };
  }
}

final backupCodesUnseenProvider =
    NotifierProvider<BackupCodesUnseen, Set<String>>(BackupCodesUnseen.new);
