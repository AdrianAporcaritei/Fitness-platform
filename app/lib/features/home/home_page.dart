import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/routing/router.dart';
import '../../core/widgets/pending_email_banner.dart';
import '../client_profile/client_profile_repository.dart';

/// Placeholder home for admins (and, until the workouts home exists,
/// clients): greeting, role, email-confirmation banner, sign out. Coaches land on the client list.
class HomePage extends ConsumerWidget {
  const HomePage({super.key, this.showBanner = true});

  /// False inside [ClientShell], which shows the banner itself.
  final bool showBanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(authControllerProvider);
    if (state is! SignedIn) return const Scaffold();
    final user = state.user;
    final role = switch (user.role) {
      UserResponseRole.coach => l.roleCoach,
      UserResponseRole.client => l.roleClient,
      UserResponseRole.admin => l.roleAdmin,
      _ => '',
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBanner &&
                      user.status == UserResponseStatus.pending) ...[
                    PendingEmailBanner(email: user.email),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    l.homeGreeting(user.firstName),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppTokens.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (user.role == UserResponseRole.client) ...[
                    _ProfileEntry(clientId: user.id),
                    const SizedBox(height: 24),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      onPressed: () =>
                          ref.read(authControllerProvider.notifier).logout(),
                      child: Text(l.signOut),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The client's way into their profile: a prompt until it exists, then a
/// plain link. Nothing while loading (no flicker); on error the link, since
/// the profile page shows the error itself.
class _ProfileEntry extends ConsumerWidget {
  const _ProfileEntry({required this.clientId});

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
