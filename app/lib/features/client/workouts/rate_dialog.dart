import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/widgets/star_rating.dart';
import '../client_workouts_repository.dart';

/// Rates a completed workout that has no stars yet (stars only, once).
Future<void> showRateDialog(
  BuildContext context,
  WidgetRef ref,
  String workoutId,
) => showDialog<void>(
  context: context,
  builder: (_) => _RateDialog(workoutId: workoutId),
);

class _RateDialog extends ConsumerStatefulWidget {
  const _RateDialog({required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends ConsumerState<_RateDialog> {
  int? _rating;
  bool _busy = false;

  Future<void> _rate(int rating) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(clientWorkoutsRepositoryProvider)
          .rate(widget.workoutId, rating);
    } on ApiError catch (e) {
      showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
      if (mounted) setState(() => _busy = false);
      return;
    }
    ref
      ..invalidate(clientHistoryProvider)
      ..invalidate(clientWorkoutProvider(widget.workoutId));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rating = _rating;
    return AlertDialog(
      title: Text(l.clientRating),
      content: StarRating(
        size: 32,
        value: rating,
        onChanged: _busy ? null : (v) => setState(() => _rating = v),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _busy || rating == null ? null : () => _rate(rating),
          child: Text(l.clientRate),
        ),
      ],
    );
  }
}
