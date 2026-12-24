import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/api_error.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/notice_banner.dart';
import '../auth/two_factor/code_step.dart';
import 'admin_repository.dart';
import 'admin_two_factor_state.dart';
import 'admin_two_factor_widgets.dart';

enum TwoFactorAction { newCodes, turnOff }

/// New backup codes, or turning two-factor login off: both need the password
/// and a code. New codes are then shown in the same dialog; they live only in
/// its state.
class AdminTwoFactorActionDialog extends StatefulWidget {
  const AdminTwoFactorActionDialog(this.action, {super.key});

  final TwoFactorAction action;

  @override
  State<AdminTwoFactorActionDialog> createState() =>
      _AdminTwoFactorActionDialogState();
}

class _AdminTwoFactorActionDialogState
    extends State<AdminTwoFactorActionDialog> {
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  bool _backup = false;
  bool _sending = false;
  ApiError? _error;

  /// The server may have replaced the codes without the answer arriving.
  bool _mayHaveReplaced = false;
  List<String>? _newCodes;
  String? _endMessage;

  bool get _turnOff => widget.action == TwoFactorAction.turnOff;

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _password.text;
    final code = twoFactorCode(_code.text, backup: _backup);
    if (_sending || password.isEmpty || code == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = container.read(adminRepositoryProvider);
    final userId = container.read(signedInUserIdProvider);
    final unseen = container.read(backupCodesUnseenProvider.notifier);
    try {
      List<String>? newCodes;
      if (_turnOff) {
        await repository.disableTwoFactor(password: password, code: code);
      } else {
        newCodes = await repository.replaceBackupCodes(
          password: password,
          code: code,
        );
      }
      unseen.set(userId, newCodes != null && !mounted);
      container.invalidate(adminTwoFactorProvider);
      if (!mounted) return;
      if (newCodes == null) return Navigator.of(context).pop();
      _password.clear();
      setState(() {
        _sending = false;
        _newCodes = newCodes;
      });
    } catch (e) {
      final error = asApiError(e);
      // The answer may be lost after the change was made.
      final mayHaveReplaced = !_turnOff && mayHaveApplied(error);
      if (mayHaveReplaced) unseen.set(userId, true);
      final on = await reloadTwoFactor(container, userId);
      final off = on == false || error.code == 'TWO_FACTOR_OFF';
      if (off) unseen.set(userId, false);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _sending = false;
        if (off) {
          _endMessage = l.error_TWO_FACTOR_OFF;
        } else {
          _error = error;
          if (mayHaveReplaced) _mayHaveReplaced = true;
        }
      });
      if (!off && !isPasswordError(error)) refocusCode(_codeFocus);
    }
  }

  void _switchKind() {
    _code.clear();
    _codeFocus.unfocus();
    setState(() {
      _backup = !_backup;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final newCodes = _newCodes;
    final endMessage = _endMessage;
    final ended = endMessage != null;
    return TwoFactorDialogFrame(
      title: switch (widget.action) {
        _ when newCodes != null => l.adminTwoFactorCodesTitle,
        _ when ended => l.twoFactorTitle,
        TwoFactorAction.newCodes => l.adminTwoFactorNewCodes,
        TwoFactorAction.turnOff => l.adminTwoFactorOffTitle,
      },
      canClose: !_sending && newCodes == null,
      codesAtRisk: newCodes != null || (_sending && !_turnOff),
      error: ended ? null : _error,
      children: newCodes != null
          ? [TwoFactorBackupCodesStep(newCodes)]
          : ended
          ? [
              TwoFactorEndStep([endMessage]),
            ]
          : _form(l),
    );
  }

  List<Widget> _form(AppLocalizations l) => [
    if (_mayHaveReplaced) ...[
      NoticeBanner(l.adminTwoFactorNewCodesUnsure),
      const SizedBox(height: 16),
    ],
    Text(_turnOff ? l.adminTwoFactorOffText : l.adminTwoFactorNewCodesText),
    const SizedBox(height: 16),
    TwoFactorPasswordField(
      controller: _password,
      enabled: !_sending,
      error: _error,
    ),
    const SizedBox(height: 16),
    Text(_backup ? l.twoFactorBackupText : l.twoFactorAppText),
    const SizedBox(height: 12),
    TwoFactorCodeField(
      controller: _code,
      focusNode: _codeFocus,
      backup: _backup,
      enabled: !_sending,
      onSubmitted: (_) => _submit(),
    ),
    if (!_backup) ...[
      const SizedBox(height: 8),
      Text(
        l.adminTwoFactorCodeHint,
        style: Theme.of(context).textTheme.bodySmall?.subtle,
      ),
    ],
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: _sending ? null : _switchKind,
        child: Text(_backup ? l.twoFactorUseApp : l.twoFactorUseBackup),
      ),
    ),
    const SizedBox(height: 16),
    ListenableBuilder(
      listenable: Listenable.merge([_password, _code]),
      builder: (context, _) => TwoFactorDialogButtons(
        secondaryLabel: l.cancel,
        onSecondary: () => Navigator.of(context).pop(),
        label: _turnOff
            ? l.adminTwoFactorTurnOff
            : l.adminTwoFactorNewCodesAction,
        destructive: _turnOff,
        busy: _sending,
        onPressed:
            _password.text.isEmpty ||
                twoFactorCode(_code.text, backup: _backup) == null
            ? null
            : _submit,
      ),
    ),
  ];
}
