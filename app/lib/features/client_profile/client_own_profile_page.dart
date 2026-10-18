import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import 'client_profile_page.dart';

/// `/profile`: the signed-in client's own profile page, with a way back home
/// (clients have no shell).
class ClientOwnProfilePage extends ConsumerWidget {
  const ClientOwnProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const Scaffold();
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(Routes.home),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: Text(l.profileBackHome),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTokens.textMuted,
                  ),
                ),
              ),
            ),
            Expanded(child: ClientProfilePage(clientId: auth.user.id)),
          ],
        ),
      ),
    );
  }
}
