import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/notice_banner.dart';
import '../../core/widgets/qr_code.dart';
import '../auth/two_factor/code_step.dart';
import 'admin_repository.dart';
import 'admin_two_factor_state.dart';
import 'admin_two_factor_widgets.dart';

enum _Step { password, key, code, backupCodes, ended }

/// Turns two-factor login on: password, QR code and key, first code, backup
/// codes. Closing it before the first code was accepted changes nothing. The
/// key and the codes live only in this dialog's state.
class AdminTwoFactorSetupDialog extends StatefulWidget {
  const AdminTwoFactorSetupDialog({super.key});

  @override
  State<AdminTwoFactorSetupDialog> createState() =>
      _AdminTwoFactorSetupDialogState();
}

class _AdminTwoFactorSetupDialogState extends State<AdminTwoFactorSetupDialog> {
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  _Step _step = _Step.password;
  bool _sending = false;
  ApiError? _error;

  /// The first code failed without an answer and the state is not known.
  bool _mayBeOn = false;
  TwoFactorSetup? _key;
  List<String> _backupCodes = const [];
  List<String> _endMessages = const [];

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _start() => setState(() {
    _sending = true;
    _error = null;
  });

  void _goTo(_Step step) => setState(() {
    _sending = false;
    _error = null;
    _step = step;
  });

  void _fail(ApiError error) => setState(() {
    _sending = false;
    _error = error;
  });

  void _end(List<String> messages) {
    _key = null;
    _endMessages = messages;
    _goTo(_Step.ended);
  }

  Future<void> _sendPassword() async {
    if (_sending || _password.text.isEmpty) return;
    _start();
    final container = ProviderScope.containerOf(context, listen: false);
    final userId = container.read(signedInUserIdProvider);
    try {
      final key = await container
          .read(adminRepositoryProvider)
          .setUpTwoFactor(_password.text);
      if (!mounted) return;
      _key = key;
      _password.clear();
      _goTo(_Step.key);
    } catch (e) {
      final error = asApiError(e);
      final alreadyOn = error.code == 'TWO_FACTOR_ALREADY_ON';
      if (alreadyOn) await reloadTwoFactor(container, userId);
      if (!mounted) return;
      if (alreadyOn) {
        _end([errorMessage(AppLocalizations.of(context), error)]);
      } else {
        _fail(error);
      }
    }
  }

  Future<void> _sendCode() async {
    final code = twoFactorCode(_code.text, backup: false);
    if (_sending || code == null) return;
    _start();
    final container = ProviderScope.containerOf(context, listen: false);
    final userId = container.read(signedInUserIdProvider);
    final unseen = container.read(backupCodesUnseenProvider.notifier);
    try {
      final refreshToken = await container
          .read(authControllerProvider.notifier)
          .currentRefreshToken();
      final backupCodes = await container
          .read(adminRepositoryProvider)
          .confirmTwoFactor(code: code, refreshToken: refreshToken);
      unseen.set(userId, !mounted);
      container.invalidate(adminTwoFactorProvider);
      if (!mounted) return;
      _key = null;
      _backupCodes = backupCodes;
      _goTo(_Step.backupCodes);
    } catch (e) {
      final error = asApiError(e);
      // The answer may be lost after it was turned on.
      final maybe = mayHaveApplied(error);
      final alreadyOn = error.code == 'TWO_FACTOR_ALREADY_ON';
      // Before loading, which may fail or end after this dialog.
      if (maybe || alreadyOn) unseen.set(userId, true);
      final on = await reloadTwoFactor(container, userId);
      if (on == true) unseen.set(userId, true);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      if (alreadyOn || on == true) {
        _end([
          if (alreadyOn) errorMessage(l, error),
          l.adminTwoFactorCodesNotShown,
        ]);
      } else if (error.code == 'TWO_FACTOR_NOT_STARTED') {
        _end([errorMessage(l, error)]);
      } else {
        _mayBeOn = on == null && (maybe || _mayBeOn);
        _fail(error);
        refocusCode(_codeFocus);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TwoFactorDialogFrame(
      title: _step == _Step.backupCodes
          ? l.adminTwoFactorCodesTitle
          : l.adminTwoFactorSetupTitle,
      canClose: !_sending && _step != _Step.backupCodes,
      codesAtRisk:
          (_step == _Step.code && _sending) || _step == _Step.backupCodes,
      error: _error,
      children: switch (_step) {
        _Step.password => _passwordStep(l),
        _Step.key => _keyStep(l, _key!),
        _Step.code => _codeStep(l),
        _Step.backupCodes => [TwoFactorBackupCodesStep(_backupCodes)],
        _Step.ended => [TwoFactorEndStep(_endMessages)],
      },
    );
  }

  List<Widget> _passwordStep(AppLocalizations l) => [
    Text(l.adminTwoFactorSetupText),
    const SizedBox(height: 16),
    TwoFactorPasswordField(
      controller: _password,
      enabled: !_sending,
      error: _error,
      onSubmitted: (_) => _sendPassword(),
    ),
    const SizedBox(height: 24),
    ValueListenableBuilder(
      valueListenable: _password,
      builder: (context, value, _) => TwoFactorDialogButtons(
        secondaryLabel: l.cancel,
        onSecondary: () => Navigator.of(context).pop(),
        label: l.twoFactorSubmit,
        busy: _sending,
        onPressed: value.text.isEmpty ? null : _sendPassword,
      ),
    ),
  ];

  List<Widget> _keyStep(AppLocalizations l, TwoFactorSetup key) => [
    Text(l.adminTwoFactorScanText),
    const SizedBox(height: 16),
    Center(child: QrCode(data: key.otpauthUri, size: 240)),
    const SizedBox(height: 16),
    Text(l.adminTwoFactorKeyText),
    const SizedBox(height: 8),
    SelectableText(
      _inGroups(key.secret),
      style: Theme.of(context).textTheme.titleMedium,
    ),
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerRight,
      child: TwoFactorCopyButton(
        label: l.adminTwoFactorCopyKey,
        text: key.secret,
      ),
    ),
    const SizedBox(height: 24),
    TwoFactorDialogButtons(
      secondaryLabel: l.cancel,
      onSecondary: () => Navigator.of(context).pop(),
      label: l.twoFactorSubmit,
      onPressed: () => _goTo(_Step.code),
    ),
  ];

  List<Widget> _codeStep(AppLocalizations l) => [
    if (_mayBeOn) ...[
      NoticeBanner(l.adminTwoFactorMayBeOn),
      const SizedBox(height: 16),
    ],
    Text(l.twoFactorAppText),
    const SizedBox(height: 16),
    TwoFactorCodeField(
      controller: _code,
      focusNode: _codeFocus,
      enabled: !_sending,
      onSubmitted: (_) => _sendCode(),
    ),
    const SizedBox(height: 16),
    Text(l.adminTwoFactorSessionsText),
    const SizedBox(height: 24),
    ValueListenableBuilder(
      valueListenable: _code,
      builder: (context, value, _) => TwoFactorDialogButtons(
        secondaryLabel: l.twoFactorBack,
        onSecondary: () => _goTo(_Step.key),
        label: l.adminTwoFactorTurnOn,
        busy: _sending,
        onPressed: twoFactorCode(value.text, backup: false) == null
            ? null
            : _sendCode,
      ),
    ),
  ];
}

/// The key in groups of four, easier to type.
String _inGroups(String key) =>
    key.replaceAllMapped(RegExp(r'.{4}(?!$)'), (m) => '${m[0]} ');
