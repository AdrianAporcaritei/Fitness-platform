import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_error_banner.dart';
import 'client_profile_repository.dart';
import 'section_card.dart';
import 'server_errors.dart';

ButtonStyle _dangerStyle() => FilledButton.styleFrom(
  backgroundColor: AppTokens.errorSurface,
  foregroundColor: AppTokens.errorText,
  side: const BorderSide(color: AppTokens.errorBorder),
);

/// Danger zone of the client's own profile.
class DeleteAccountSection extends StatelessWidget {
  const DeleteAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard(
      title: l.deleteAccountTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteAccountIntro),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => DeleteAccountDialog.show(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTokens.errorText,
              side: const BorderSide(color: AppTokens.errorBorder),
            ),
            child: Text(l.deleteAccountTitle),
          ),
        ],
      ),
    );
  }
}

/// Confirms account deletion with a checkbox and the password, then signs out.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const DeleteAccountDialog(),
  );

  @override
  ConsumerState<DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _server = ServerErrors();
  final _password = TextEditingController();
  String? _wrongPassword;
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
    _server.clear();
    _wrongPassword = null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _clearErrors();
      _submitting = true;
    });
    final l = AppLocalizations.of(context);
    // Read before the await: the sign-out must happen even if the dialog is
    // gone by then.
    final auth = ref.read(authControllerProvider.notifier);
    try {
      await ref
          .read(clientProfileRepositoryProvider)
          .deleteAccount(_password.text);
    } catch (e) {
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      if (!mounted) return;
      setState(() {
        _submitting = false;
        if (error.code == 'INVALID_CURRENT_PASSWORD') {
          _wrongPassword = errorMessage(l, error);
        } else {
          _server.set(l, error, const {'password'});
        }
      });
      return;
    }
    if (mounted) Navigator.of(context).pop();
    await auth.endAfterAccountDeletion();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final banner = _server.banner;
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
                  l.deleteAccountTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                Text(l.deleteAccountListIntro),
                const SizedBox(height: 8),
                for (final item in l.deleteAccountListItems.split('\n'))
                  Text('• $item'),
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
                  errorText: _wrongPassword ?? _server.field(l, 'password'),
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
                      style: _dangerStyle(),
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.deleteAccountConfirmButton),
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
