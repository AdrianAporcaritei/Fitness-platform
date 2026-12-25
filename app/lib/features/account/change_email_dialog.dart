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

/// Asks to change the email of the signed-in user. It takes effect once the
/// link sent to the new address is opened.
class ChangeEmailDialog extends ConsumerStatefulWidget {
  const ChangeEmailDialog({super.key});

  @override
  ConsumerState<ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends ConsumerState<ChangeEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;
  ApiError? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    // Taken now: the confirmation shows even if the dialog is gone by then.
    final messenger = ScaffoldMessenger.of(context);
    final done = AppLocalizations.of(context).accountEmailLinkSent;
    final auth = ref.read(authControllerProvider.notifier);
    try {
      await ref
          .read(accountRepositoryProvider)
          .requestEmailChange(
            newEmail: _email.text.trim(),
            currentPassword: _password.text,
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      });
      return;
    }
    // The card shows the pending address from the reloaded user.
    try {
      await auth.reloadUser();
    } catch (_) {
      // The link is sent regardless.
    }
    if (mounted) Navigator.of(context).pop();
    showAppSnackOn(messenger, done, kind: SnackKind.success);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    String? fieldError(String field) {
      final code = error?.fieldCode(field);
      return code == null ? null : fieldErrorMessage(l, code);
    }

    final emailError = switch (error?.code) {
      'EMAIL_TAKEN' || 'EMAIL_UNCHANGED' => errorMessage(l, error!),
      _ => fieldError('newEmail'),
    };
    final passwordError = error?.code == 'INVALID_CURRENT_PASSWORD'
        ? errorMessage(l, error!)
        : fieldError('currentPassword');
    return AccountDialog(
      title: l.accountChangeEmail,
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
                  emailError == null &&
                  passwordError == null) ...[
                FormErrorBanner(errorMessage(l, error)),
                const SizedBox(height: 16),
              ],
              Text(
                l.accountChangeEmailHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l.accountNewEmail,
                controller: _email,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                errorText: emailError,
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l.currentPasswordLabel,
                controller: _password,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                errorText: passwordError,
                validator: validateRequired,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
