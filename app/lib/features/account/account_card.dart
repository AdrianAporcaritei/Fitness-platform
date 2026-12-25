import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/user_avatar.dart';
import '../client_profile/section_card.dart';
import 'avatar_picker_dialog.dart';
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
            ],
          ),
        ],
      ),
    );
  }
}
