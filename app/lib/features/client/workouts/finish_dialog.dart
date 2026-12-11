import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/widgets/star_rating.dart';
import '../client_workouts_repository.dart';
import 'skip_dialog.dart';
import '../../overview/overview_repository.dart';

/// Finishes [workout]: effort 1–10, stars 1–5 and a comment, all optional.
/// With no ticked set it explains and offers Skip instead (cancel, then the
/// skip dialog). The workout and the lists are refreshed after a change.
Future<void> showFinishDialog(
  BuildContext context,
  WidgetRef ref,
  ClientWorkoutResponse workout,
) async {
  final ticked = workout.exercises.any((e) => e.sets.any((s) => s.done));
  if (ticked) {
    await showDialog<void>(
      context: context,
      builder: (_) => _FinishDialog(workoutId: workout.id),
    );
    return;
  }
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final skip = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.clientFinish),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Text(l.clientFinishNoSets),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.clientSkip),
        ),
      ],
    ),
  );
  if (skip != true) return;
  try {
    // Skipping needs a PLANNED workout; nothing is ticked, so cancel first.
    await ref.read(clientWorkoutsRepositoryProvider).cancel(workout.id);
  } on ApiError catch (e) {
    showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
    return;
  }
  ref
    ..invalidate(clientTodayProvider)
    ..invalidate(overviewProvider)
    ..invalidate(clientWorkoutProvider(workout.id));
  if (!context.mounted) return;
  await showSkipDialog(context, ref, workout.id);
}

class _FinishDialog extends ConsumerStatefulWidget {
  const _FinishDialog({required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<_FinishDialog> createState() => _FinishDialogState();
}

class _FinishDialogState extends ConsumerState<_FinishDialog> {
  final _comment = TextEditingController();
  int? _effort;
  int? _rating;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final comment = _comment.text.trim();
    setState(() => _busy = true);
    try {
      await ref
          .read(clientWorkoutsRepositoryProvider)
          .finish(
            widget.workoutId,
            effort: _effort,
            rating: _rating,
            comment: comment.isEmpty ? null : comment,
          );
    } on ApiError catch (e) {
      showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
      if (mounted) setState(() => _busy = false);
      return;
    }
    ref
      ..invalidate(clientTodayProvider)
      ..invalidate(overviewProvider)
      ..invalidate(clientHistoryProvider)
      ..invalidate(clientWorkoutProvider(widget.workoutId));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final heading = Theme.of(context).textTheme.titleSmall;
    return AlertDialog(
      title: Text(l.clientFinish),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.clientEffort, style: heading),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var n = 1; n <= 10; n++)
                    ChoiceChip(
                      key: ValueKey('effort-$n'),
                      label: Text('$n'),
                      selected: _effort == n,
                      onSelected: _busy
                          ? null
                          : (selected) =>
                                setState(() => _effort = selected ? n : null),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l.clientRating, style: heading),
              StarRating(
                size: 32,
                value: _rating,
                onChanged: _busy ? null : (v) => setState(() => _rating = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _comment,
                enabled: !_busy,
                maxLength: 2000,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(labelText: l.clientComment),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _finish,
          child: Text(l.clientFinish),
        ),
      ],
    );
  }
}
