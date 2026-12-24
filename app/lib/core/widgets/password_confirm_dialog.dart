import 'package:flutter/material.dart';

import '../errors/api_error.dart';
import '../errors/error_messages.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'app_text_field.dart';
import 'form_error_banner.dart';

/// Confirms something irreversible with a checkbox and the signed-in user's
/// own password. Stays open, showing the error, while [onConfirm] fails.
class PasswordConfirmDialog extends StatefulWidget {
  const PasswordConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.onConfirm,
    required this.onDone,
  });

  final String title;

  /// What will happen, above the password.
  final List<Widget> body;

  final String confirmLabel;

  /// Does it; failures are thrown as [ApiError].
  final Future<void> Function(String password) onConfirm;

  /// Runs once [onConfirm] succeeded, even if the dialog is gone by then.
  final VoidCallback onDone;

  Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => this,
  );

  @override
  State<PasswordConfirmDialog> createState() => _PasswordConfirmDialogState();
}

class _PasswordConfirmDialogState extends State<PasswordConfirmDialog> {
  final _password = TextEditingController();
  String? _passwordError;
  String? _banner;
  bool _understood = false;
  bool _submitting = false;

  bool get _canSubmit =>
      _understood && _password.text.isNotEmpty && !_submitting;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _clearErrors() {
    _passwordError = null;
    _banner = null;
  }

  void _showError(AppLocalizations l, ApiError error) {
    final field = error.fieldErrors
        .where((f) => f.field == 'password')
        .firstOrNull;
    if (error.code == 'INVALID_CURRENT_PASSWORD') {
      _passwordError = errorMessage(l, error);
    } else if (field != null) {
      _passwordError = fieldErrorMessage(l, field.code);
    } else {
      _banner = errorMessage(l, error);
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _clearErrors();
      _submitting = true;
    });
    final l = AppLocalizations.of(context);
    final onDone = widget.onDone;
    try {
      await widget.onConfirm(_password.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _showError(l, e is ApiError ? e : const ApiError(code: 'UNKNOWN'));
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final banner = _banner;
    return PopScope(
      // Browser back or Escape must not hide a deletion that is still running.
      canPop: !_submitting,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                ...widget.body,
                const SizedBox(height: 8),
                Text(
                  l.deleteAccountIrreversible,
                  style: const TextStyle(color: AppTokens.errorText),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l.deleteAccountPasswordLabel,
                  controller: _password,
                  obscure: true,
                  autofillHints: const [AutofillHints.password],
                  errorText: _passwordError,
                  onChanged: (_) => setState(_clearErrors),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _understood,
                  onChanged: _submitting
                      ? null
                      : (v) => setState(() => _understood = v ?? false),
                  title: Text(l.deleteAccountConfirmCheckbox),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: 8,
                  overflowSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTokens.textMuted,
                      ),
                      child: Text(l.cancel),
                    ),
                    FilledButton(
                      onPressed: _canSubmit ? _submit : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTokens.errorSurface,
                        foregroundColor: AppTokens.errorText,
                        side: const BorderSide(color: AppTokens.errorBorder),
                      ),
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.confirmLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
