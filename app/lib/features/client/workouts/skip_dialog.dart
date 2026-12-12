import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../client_workouts_repository.dart';
import '../../overview/overview_repository.dart';

/// Asks for an optional reason, then skips the workout. Returns true when it
/// was skipped; a failure shows a snackbar and returns false.
Future<bool> showSkipDialog(
  BuildContext context,
  WidgetRef ref,
  String workoutId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);
  final reason = await showDialog<String>(
    context: context,
    builder: (_) => const _SkipDialog(),
  );
  if (reason == null) return false;
  try {
    await ref
        .read(clientWorkoutsRepositoryProvider)
        .skip(workoutId, reason.trim().isEmpty ? null : reason.trim());
  } on ApiError catch (e) {
    showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
    return false;
  }
  ref
    ..invalidate(clientTodayProvider)
    ..invalidate(overviewProvider)
    ..invalidate(clientHistoryProvider)
    ..invalidate(clientUpcomingProvider)
    ..invalidate(clientWorkoutProvider(workoutId));
  return true;
}

class _SkipDialog extends StatefulWidget {
  const _SkipDialog();

  @override
  State<_SkipDialog> createState() => _SkipDialogState();
}

class _SkipDialogState extends State<_SkipDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.clientSkipTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: TextField(
          controller: _reason,
          maxLength: 2000,
          maxLines: 3,
          minLines: 2,
          autofocus: true,
          decoration: InputDecoration(labelText: l.clientSkipReason),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reason.text),
          child: Text(l.clientSkip),
        ),
      ],
    );
  }
}
