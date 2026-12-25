import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_error_banner.dart';
import 'account_dialog.dart';

/// Changes the signed-in user's first and last name.
class NameDialog extends ConsumerStatefulWidget {
  const NameDialog({
    super.key,
    required this.firstName,
    required this.lastName,
  });

  final String firstName;
  final String lastName;

  @override
  ConsumerState<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends ConsumerState<NameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.firstName);
  late final _last = TextEditingController(text: widget.lastName);
  bool _saving = false;
  ApiError? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateMe(
            UpdateMeRequest(
              firstName: _first.text.trim(),
              lastName: _last.text.trim(),
            ),
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    String? fieldError(String field) {
      final code = error?.fieldCode(field);
      return code == null ? null : fieldErrorMessage(l, code);
    }

    final firstError = fieldError('firstName');
    final lastError = fieldError('lastName');
    return AccountDialog(
      title: l.accountChangeName,
      busy: _saving,
      actions: [
        AccountDialogCancel(busy: _saving),
        AccountDialogSave(busy: _saving, onPressed: _submit),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null && firstError == null && lastError == null) ...[
              FormErrorBanner(errorMessage(l, error)),
              const SizedBox(height: 16),
            ],
            // Room for the floating label of the first field.
            const SizedBox(height: 8),
            AppTextField(
              label: l.firstNameLabel,
              controller: _first,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              errorText: firstError,
              validator: validateName,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: l.lastNameLabel,
              controller: _last,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.familyName],
              errorText: lastError,
              validator: validateName,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
    );
  }
}
