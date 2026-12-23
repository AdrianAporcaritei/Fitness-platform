import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/widgets/language_switch.dart';
import 'legal_texts.dart';

/// `/terms` and `/privacy`: readable by anyone, signed in or not.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.root),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: LanguageSwitch(),
          ),
        ],
      ),
      body: SelectionArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (document) {
                    LegalDocument.terms => l.legalTerms,
                    LegalDocument.privacy => l.legalPrivacy,
                  }, style: text.headlineMedium),
                  const SizedBox(height: 4),
                  Text(l.legalVersionLine(legalVersion), style: text.bodySmall),
                  for (final section in legalSections(document, language)) ...[
                    const SizedBox(height: 24),
                    Text(section.title, style: text.titleLarge),
                    for (final line in section.lines)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          line.startsWith('- ')
                              ? '• ${line.substring(2)}'
                              : line,
                          style: text.bodyLarge,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Links to both documents. Pushed, so a half-filled form underneath is kept.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, this.alignment = WrapAlignment.center});

  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      alignment: alignment,
      children: [
        TextButton(
          onPressed: () => context.push(Routes.terms),
          child: Text(l.legalTerms),
        ),
        TextButton(
          onPressed: () => context.push(Routes.privacy),
          child: Text(l.legalPrivacy),
        ),
      ],
    );
  }
}
