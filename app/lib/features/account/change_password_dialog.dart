import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/app_snack.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_error_banner.dart';
import 'account_dialog.dart';
import 'account_repository.dart';

/// Changes the password of the signed-in user, who stays signed in here.
class ChangePasswordDialog extends ConsumerStatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  ConsumerState<ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  ApiError? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    // Taken now: the confirmation shows even if the dialog is gone by then.
    final messenger = ScaffoldMessenger.of(context);
    final done = AppLocalizations.of(context).accountPasswordChanged;
    final auth = ref.read(authControllerProvider.notifier);
    final state = ref.read(authControllerProvider);
    final emailPending = state is SignedIn && state.user.pendingEmail != null;
    try {
      await ref
          .read(accountRepositoryProvider)
          .changePassword(current: _current.text, next: _next.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
    showAppSnackOn(messenger, done, kind: SnackKind.success);
    // The server cancelled the pending email change along with it.
    if (emailPending) {
      try {
        await auth.reloadUser();
      } catch (_) {
        // The password is changed regardless; the line goes on the next load.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    String? fieldError(String field) {
      final code = error?.fieldCode(field);
      return code == null ? null : fieldErrorMessage(l, code);
    }

    final currentError =
        error != null && error.code == 'INVALID_CURRENT_PASSWORD'
        ? errorMessage(l, error)
        : fieldError('currentPassword');
    final nextError = fieldError('newPassword');
    return AccountDialog(
      title: l.accountChangePassword,
      busy: _saving,
      actions: [
        AccountDialogCancel(busy: _saving),
        AccountDialogSave(busy: _saving, onPressed: _submit),
      ],
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null &&
                  currentError == null &&
                  nextError == null) ...[
                FormErrorBanner(errorMessage(l, error)),
                const SizedBox(height: 16),
              ],
              // Room for the floating label of the first field.
              const SizedBox(height: 8),
              AppTextField(
                label: l.currentPasswordLabel,
                controller: _current,
                obscure: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                errorText: currentError,
                validator: validateRequired,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l.newPasswordLabel,
                controller: _next,
                obscure: true,
                hint: l.passwordHint,
                textInputAction: TextInputAction.next,
                // Not newPassword: see SignupForm (iOS hides the keyboard).
                autofillHints: const [AutofillHints.password],
                errorText: nextError,
                validator: validateNewPassword,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l.confirmPasswordLabel,
                controller: _confirm,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: (v) => validatePasswordConfirmation(v, _next.text),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
