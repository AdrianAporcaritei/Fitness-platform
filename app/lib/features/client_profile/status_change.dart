import 'package:flutter/material.dart';

import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/app_snack.dart';

/// Runs a status change, then calls [reload]. When it fails the localized
/// message is shown first (the entry may have changed or disappeared, so the
/// list is reloaded either way). [reload] runs after an await, so it must
/// check that its widget is still mounted.
Future<void> runStatusChange(
  BuildContext context, {
  required Future<void> Function() change,
  required VoidCallback reload,
}) async {
  final l = AppLocalizations.of(context);
  try {
    await change();
  } on ApiError catch (e) {
    if (context.mounted) {
      showAppSnack(context, errorMessage(l, e), kind: SnackKind.error);
    }
  } catch (_) {
    if (context.mounted) {
      showAppSnack(
        context,
        errorMessage(l, const ApiError(code: 'UNKNOWN')),
        kind: SnackKind.error,
      );
    }
  }
  reload();
}
