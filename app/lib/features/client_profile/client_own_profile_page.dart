import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../legal/legal_page.dart';
import 'client_profile_page.dart';
import 'delete_account_dialog.dart';
import 'section_card.dart';

/// `/profile`: the signed-in client's own profile page (inside the client
/// shell, which has the way home).
class ClientOwnProfilePage extends ConsumerWidget {
  const ClientOwnProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const Scaffold();
    return Scaffold(
      body: ClientProfilePage(
        clientId: auth.user.id,
        footer: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LegalSection(),
            SizedBox(height: 16),
            DeleteAccountSection(),
          ],
        ),
      ),
    );
  }
}

/// The legal texts and how to withdraw the consent for health data.
class _LegalSection extends StatelessWidget {
  const _LegalSection();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard(
      title: l.legalSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.legalSectionText),
          const SizedBox(height: 8),
          const LegalLinks(alignment: WrapAlignment.start),
        ],
      ),
    );
  }
}
