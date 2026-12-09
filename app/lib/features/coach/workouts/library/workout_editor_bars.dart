import 'package:flutter/material.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';

/// Top of the workout editor: back, title, Duplicate and Delete (existing
/// workouts only) and Save. A null callback disables its button.
class EditorHeader extends StatelessWidget {
  const EditorHeader({
    super.key,
    required this.title,
    required this.narrow,
    required this.existing,
    required this.onBack,
    required this.onDuplicate,
    required this.onDelete,
    required this.onSave,
    this.backTooltip,
  });

  /// Tooltip of the back button; defaults to "Back to workouts".
  final String? backTooltip;

  /// The workout's name; empty shows "New workout".
  final String title;

  /// Icon-only Duplicate and Delete.
  final bool narrow;
  final bool existing;
  final VoidCallback onBack;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: backTooltip ?? l.workoutBackToList,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title.isEmpty ? l.workoutNewTitle : title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (existing && narrow) ...[
          IconButton(
            tooltip: l.workoutDuplicate,
            onPressed: onDuplicate,
            icon: const Icon(Icons.copy_outlined),
          ),
          IconButton(
            tooltip: l.workoutDelete,
            onPressed: onDelete,
            color: AppTokens.errorText,
            icon: const Icon(Icons.delete_outline),
          ),
        ] else if (existing) ...[
          TextButton.icon(
            onPressed: onDuplicate,
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: Text(l.workoutDuplicate),
          ),
          TextButton.icon(
            onPressed: onDelete,
            style: TextButton.styleFrom(foregroundColor: AppTokens.errorText),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(l.workoutDelete),
          ),
        ],
        const SizedBox(width: 8),
        FilledButton(onPressed: onSave, child: Text(l.workoutSave)),
      ],
    );
  }
}

/// Bottom of the workout editor: "N exercises added", Cancel and Save.
class EditorBottomBar extends StatelessWidget {
  const EditorBottomBar({
    super.key,
    required this.exerciseCount,
    required this.gutter,
    required this.onCancel,
    required this.onSave,
  });

  final int exerciseCount;
  final double gutter;
  final VoidCallback onCancel;

  /// Null disables Save (while saving).
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTokens.surface,
        border: Border(top: BorderSide(color: AppTokens.border)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, 10, gutter, 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.workoutExercisesAdded(exerciseCount),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium!.muted,
              ),
            ),
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(foregroundColor: AppTokens.textMuted),
              child: Text(l.workoutCancel),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: onSave, child: Text(l.workoutSave)),
          ],
        ),
      ),
    );
  }
}

/// Placeholder shown while the workout has no exercises; [error] is the
/// message for the `exercises` field.
class EmptyExercises extends StatelessWidget {
  const EmptyExercises({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        border: Border.all(
          color: error == null ? AppTokens.borderStrong : AppTokens.errorBorder,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.fitness_center,
            size: 36,
            color: AppTokens.textSubtle,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).workoutEmptyEditor,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!.muted,
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: AppTokens.errorText),
            ),
          ],
        ],
      ),
    );
  }
}
