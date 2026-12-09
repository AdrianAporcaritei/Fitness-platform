import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

enum SnackKind { success, error, info }

/// Shows a themed SnackBar with a coloured left edge and icon, replacing the
/// one currently showing.
void showAppSnack(
  BuildContext context,
  String text, {
  SnackKind kind = SnackKind.info,
  SnackBarAction? action,
}) => showAppSnackOn(
  ScaffoldMessenger.of(context),
  text,
  kind: kind,
  action: action,
);

/// Like [showAppSnack] but on a messenger captured earlier, so the message
/// still shows after the widget that raised it is gone (e.g. after an await).
void showAppSnackOn(
  ScaffoldMessengerState messenger,
  String text, {
  SnackKind kind = SnackKind.info,
  SnackBarAction? action,
}) {
  final l10n = AppLocalizations.of(messenger.context);
  final (color, icon, label) = switch (kind) {
    SnackKind.success => (
      AppTokens.success,
      Icons.check_circle_outline,
      l10n.snackSuccess,
    ),
    SnackKind.error => (
      AppTokens.errorText,
      Icons.error_outline,
      l10n.snackError,
    ),
    SnackKind.info => (AppTokens.info, Icons.info_outline, l10n.snackInfo),
  };
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        action: action,
        content: Row(
          children: [
            Container(width: 3, height: 24, color: color),
            const SizedBox(width: 12),
            Semantics(
              container: true,
              label: label,
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}
