import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import 'legal_page.dart';
import 'legal_texts.dart';

/// What is ticked in [ConsentFields]. Nothing is ticked in advance.
class ConsentChoice {
  const ConsentChoice({this.terms = false, this.healthData = false});

  final bool terms, healthData;

  bool isComplete({required bool forClient}) =>
      terms && (healthData || !forClient);

  LegalConsent toRequest() =>
      LegalConsent(version: legalVersion, terms: terms, healthData: healthData);
}

/// The consent boxes, the second one only [forClient], and links to the texts.
class ConsentFields extends StatelessWidget {
  const ConsentFields({
    super.key,
    required this.forClient,
    required this.value,
    required this.onChanged,
    this.showMissing = false,
  });

  final bool forClient;
  final ConsentChoice value;
  final ValueChanged<ConsentChoice>? onChanged;

  /// Marks the boxes that still have to be ticked.
  final bool showMissing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final onChanged = this.onChanged;
    Widget box(String label, bool checked, ConsentChoice Function(bool) next) =>
        CheckboxListTile(
          value: checked,
          onChanged: onChanged == null
              ? null
              : (v) => onChanged(next(v ?? false)),
          title: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          isError: showMissing && !checked,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        box(
          l.consentTerms,
          value.terms,
          (v) => ConsentChoice(terms: v, healthData: value.healthData),
        ),
        if (forClient)
          box(
            l.consentHealthData,
            value.healthData,
            (v) => ConsentChoice(terms: value.terms, healthData: v),
          ),
        const LegalLinks(alignment: WrapAlignment.start),
        if (showMissing && !value.isComplete(forClient: forClient))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l.consentMissing,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
