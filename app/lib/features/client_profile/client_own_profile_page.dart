import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../account/account_card.dart';
import '../account/legal_section.dart';
import 'client_profile_page.dart';
import 'client_profile_repository.dart';
import 'delete_account_dialog.dart';

/// `/profile`: the signed-in client's own profile page (inside the client
/// shell, which has the way home).
class ClientOwnProfilePage extends ConsumerWidget {
  const ClientOwnProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const Scaffold();
    // The page's heading shows the name from the client summary: load it
    // again when the account's changes.
    ref.listen(
      authControllerProvider.select(
        (a) => a is SignedIn ? (a.user.firstName, a.user.lastName) : null,
      ),
      (previous, next) {
        // Not on signing out: there is nothing to load then.
        if (previous != null && next != null) {
          ref.invalidate(clientSummaryProvider(auth.user.id));
        }
      },
    );
    return Scaffold(
      body: ClientProfilePage(
        clientId: auth.user.id,
        header: const AccountCard(),
        footer: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LegalSection(healthDataNote: true),
            SizedBox(height: 16),
            DeleteAccountSection(),
          ],
        ),
      ),
    );
  }
}
