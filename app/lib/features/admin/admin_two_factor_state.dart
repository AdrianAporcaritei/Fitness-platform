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

/// Whether the server may hold backup codes that never reached the admin,
/// because the answer with them was lost. The Security page then advises to
/// create new ones. Kept until codes are shown, two-factor login is turned
/// off, or someone else signs in; the codes themselves are never here.
class BackupCodesUnseen extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(
      authControllerProvider.select((a) => a is SignedIn ? a.user.id : null),
    );
    return false;
  }

  void set(bool value) => state = value;
}

final backupCodesUnseenProvider = NotifierProvider<BackupCodesUnseen, bool>(
  BackupCodesUnseen.new,
);
