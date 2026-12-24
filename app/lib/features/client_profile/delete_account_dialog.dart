import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/password_confirm_dialog.dart';
import 'client_profile_repository.dart';
import 'section_card.dart';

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

/// Deletes the signed-in client's account, then signs out.
class DeleteAccountDialog extends ConsumerWidget {
  const DeleteAccountDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const DeleteAccountDialog(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Read here: the sign-out must happen even if the dialog is gone.
    final auth = ref.read(authControllerProvider.notifier);
    return PasswordConfirmDialog(
      title: l.deleteAccountTitle,
      body: [
        Text(l.deleteAccountListIntro),
        const SizedBox(height: 8),
        for (final item in l.deleteAccountListItems.split('\n'))
          Text('• $item'),
      ],
      confirmLabel: l.deleteAccountConfirmButton,
      onConfirm: ref.read(clientProfileRepositoryProvider).deleteAccount,
      onDone: auth.endAfterAccountDeletion,
    );
  }
}
