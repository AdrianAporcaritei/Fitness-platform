import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/ui/app_snack.dart';
import '../../core/widgets/user_avatar.dart';
import '../client_profile/section_card.dart';
import 'account_repository.dart';
import 'avatar_picker_dialog.dart';
import 'change_email_dialog.dart';
import 'change_password_dialog.dart';
import 'name_dialog.dart';

/// The signed-in user's own account: avatar, name, email and password.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const SizedBox.shrink();
    final user = auth.user;
    final name = '${user.firstName} ${user.lastName}';
    final text = Theme.of(context).textTheme;

    void open(Widget dialog) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );

    return SectionCard(
      title: l.accountSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(name: name, avatar: user.avatar, radius: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleMedium),
                    Text(user.email, style: text.bodyMedium!.subtle),
                  ],
                ),
              ),
            ],
          ),
          if (user.pendingEmail case final pending?) ...[
            const SizedBox(height: 12),
            _PendingEmail(pending),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => open(AvatarPickerDialog(current: user.avatar)),
                child: Text(l.accountChangeAvatar),
              ),
              OutlinedButton(
                onPressed: () => open(
                  NameDialog(
                    firstName: user.firstName,
                    lastName: user.lastName,
                  ),
                ),
                child: Text(l.accountChangeName),
              ),
              OutlinedButton(
                onPressed: () => open(const ChangePasswordDialog()),
                child: Text(l.accountChangePassword),
              ),
              OutlinedButton(
                onPressed: () => open(const ChangeEmailDialog()),
                child: Text(l.accountChangeEmail),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The email change waiting for its link to be opened, with Resend and Cancel.
class _PendingEmail extends ConsumerStatefulWidget {
  const _PendingEmail(this.email);

  final String email;

  @override
  ConsumerState<_PendingEmail> createState() => _PendingEmailState();
}

class _PendingEmailState extends ConsumerState<_PendingEmail> {
  bool _busy = false;

  /// Runs [action], then reloads the user when [reload]; a change that is gone
  /// on the server is reloaded too. [done] is the confirmation, if any.
  Future<void> _run(
    Future<void> Function() action, {
    bool reload = false,
    String? done,
  }) async {
    setState(() => _busy = true);
    // Taken now: this line is gone once the user no longer has a change.
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    ApiError? error;
    try {
      await action();
    } catch (e) {
      error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
    }
    if (error?.code == 'NO_PENDING_EMAIL_CHANGE' || (error == null && reload)) {
      try {
        await auth.reloadUser();
      } on ApiError catch (e) {
        error ??= e;
      }
    }
    if (mounted) setState(() => _busy = false);
    if (error != null) {
      showAppSnackOn(messenger, errorMessage(l, error), kind: SnackKind.error);
    } else if (done != null) {
      showAppSnackOn(messenger, done, kind: SnackKind.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final repository = ref.watch(accountRepositoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.accountEmailPending(widget.email),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _run(
                      repository.resendEmailChange,
                      done: l.accountEmailLinkSent,
                    ),
              child: Text(l.resend),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _run(repository.cancelEmailChange, reload: true),
              child: Text(l.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
