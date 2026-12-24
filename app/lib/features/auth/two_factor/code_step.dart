import 'package:flutter/material.dart';

import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../../core/widgets/primary_button.dart';

final _whitespace = RegExp(r'\s+');
final _appCode = RegExp(r'^[0-9]{6}$');

/// The code to send for what was [typed], or null while it is incomplete.
/// App codes may be pasted with spaces; the server reads backup codes loosely.
String? twoFactorCode(String typed, {required bool backup}) {
  if (backup) {
    final code = typed.trim();
    return code.isEmpty ? null : code;
  }
  final code = typed.replaceAll(_whitespace, '');
  return _appCode.hasMatch(code) ? code : null;
}

/// Focuses the code field again after an error: sending took its focus away.
/// Call it when the field is about to be enabled: only after the next frame can
/// it have the focus.
void refocusCode(FocusNode field) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (field.context?.mounted ?? false) field.requestFocus();
    });

/// Input for a code from the authenticator app or, with [backup], a backup
/// code. It is not focused when it first appears: iOS would then show no
/// keyboard. After an error, [refocusCode] gives the focus back.
class TwoFactorCodeField extends StatelessWidget {
  const TwoFactorCodeField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.backup = false,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool backup;
  final bool enabled;
  final void Function(String)? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppTextField(
      // A new field per kind: an open keyboard would keep its old layout.
      key: ValueKey(backup),
      label: backup ? l.twoFactorBackupLabel : l.twoFactorAppLabel,
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autocorrect: false,
      // Backup codes have letters: a numeric keyboard could not type them.
      keyboardType: backup ? TextInputType.text : TextInputType.number,
      autofillHints: backup ? null : const [AutofillHints.oneTimeCode],
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted,
    );
  }
}

/// Second step of a sign-in or password reset: asks for a two-factor code.
///
/// An error thrown by [onSubmit] is shown here and the typed code stays. When
/// [onSubmit] completes, the step is over: it stays disabled until its page
/// replaces it.
class CodeStep extends StatefulWidget {
  const CodeStep({super.key, required this.onSubmit, required this.onBack});

  final Future<void> Function(String code) onSubmit;
  final VoidCallback onBack;

  @override
  State<CodeStep> createState() => _CodeStepState();
}

class _CodeStepState extends State<CodeStep> {
  final _typed = TextEditingController();
  final _focus = FocusNode();
  bool _backup = false;
  bool _sending = false;
  ApiError? _error;

  @override
  void dispose() {
    _typed.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = twoFactorCode(_typed.text, backup: _backup);
    if (_sending || code == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    ApiError error;
    try {
      await widget.onSubmit(code);
      return;
    } on ApiError catch (e) {
      error = e;
    } catch (_) {
      error = const ApiError(code: 'UNKNOWN');
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
    });
    refocusCode(_focus);
  }

  void _switchKind() {
    _typed.clear();
    _focus.unfocus();
    setState(() {
      _backup = !_backup;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          FormErrorBanner(detailedErrorMessage(l, error)),
          const SizedBox(height: 16),
        ],
        // Announced: the step replaces the form without a new page.
        Semantics(
          container: true,
          liveRegion: true,
          child: Text(_backup ? l.twoFactorBackupText : l.twoFactorAppText),
        ),
        const SizedBox(height: 16),
        TwoFactorCodeField(
          controller: _typed,
          focusNode: _focus,
          backup: _backup,
          enabled: !_sending,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 24),
        ValueListenableBuilder(
          valueListenable: _typed,
          builder: (context, value, _) => PrimaryButton(
            label: l.twoFactorSubmit,
            loading: _sending,
            onPressed: twoFactorCode(value.text, backup: _backup) == null
                ? null
                : _submit,
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _sending ? null : _switchKind,
          child: Text(
            _backup ? l.twoFactorUseApp : l.twoFactorUseBackup,
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          onPressed: _sending ? null : widget.onBack,
          child: Text(l.twoFactorBack),
        ),
      ],
    );
  }
}
