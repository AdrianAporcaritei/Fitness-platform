import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../client_profile/section_card.dart';
import '../legal/legal_page.dart';

/// The legal texts and, with [healthDataNote] (the client's page), how to
/// withdraw the consent for health data.
class LegalSection extends StatelessWidget {
  const LegalSection({super.key, this.healthDataNote = false});

  final bool healthDataNote;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard(
      title: l.legalSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (healthDataNote) ...[
            Text(l.legalSectionText),
            const SizedBox(height: 8),
          ],
          const LegalLinks(alignment: WrapAlignment.start),
        ],
      ),
    );
  }
}
