import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import 'account_card.dart';
import 'legal_section.dart';

/// `/coach/profile`: the coach's own account and the legal texts (inside the
/// coach shell).
class CoachProfilePage extends StatelessWidget {
  const CoachProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
            children: [
              Text(
                l.coachProfileTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              const AccountCard(),
              const LegalSection(),
            ],
          );
        },
      ),
    );
  }
}
