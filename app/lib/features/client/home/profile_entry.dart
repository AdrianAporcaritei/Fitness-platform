import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../client_profile/client_profile_repository.dart';

/// The client's way into their profile: a prompt until it exists, then a
/// plain link. Nothing while loading (no flicker); on error the link, since
/// the profile page shows the error itself.
class ProfileEntry extends ConsumerWidget {
  const ProfileEntry({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(clientProfileProvider(clientId));
    if (profile.isLoading && !profile.hasValue && !profile.hasError) {
      return const SizedBox.shrink();
    }
    if (profile.hasValue && profile.value == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.homeCompleteProfileTitle,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                l.homeCompleteProfileBody,
                style: const TextStyle(color: AppTokens.textMuted),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go(Routes.profile),
                child: Text(l.completeProfile),
              ),
            ],
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => context.go(Routes.profile),
        icon: const Icon(Icons.person_outline, size: 18),
        label: Text(l.homeMyProfile),
      ),
    );
  }
}
