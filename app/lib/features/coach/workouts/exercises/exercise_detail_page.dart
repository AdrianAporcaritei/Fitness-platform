import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../workouts_tabs.dart';
import 'exercise_labels.dart';
import 'exercises_repository.dart';

/// One exercise: muscles, equipment, a media placeholder and instructions,
/// with Duplicate (global), or Edit and Delete (the coach's own).
class ExerciseDetailPage extends ConsumerStatefulWidget {
  const ExerciseDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends ConsumerState<ExerciseDetailPage> {
  /// A request is running; set synchronously so a double tap sends one.
  bool _busy = false;

  Future<void> _duplicate() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final copy = await ref
          .read(exercisesRepositoryProvider)
          .duplicate(widget.id);
      ref.invalidate(exerciseListProvider);
      if (mounted) context.go(Routes.coachExercise(copy.id));
    } on ApiError catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.exerciseDeleteConfirmTitle,
      body: l.exerciseDeleteConfirmBody,
      confirmLabel: l.exerciseDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted || _busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(exercisesRepositoryProvider).delete(widget.id);
      ref.invalidate(exerciseListProvider);
      ref.invalidate(exerciseProvider(widget.id));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.exerciseDeleted)));
      if (mounted) context.go(Routes.coachExercises);
    } on ApiError catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fail(ApiError e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(errorMessage(AppLocalizations.of(context), e))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(exerciseProvider(widget.id));
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            WorkoutsTabs(location: Routes.coachExercises),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go(Routes.coachExercises),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(l.exerciseBackToList),
              ),
            ),
            const SizedBox(height: 8),
            if (result.hasError && !result.isLoading)
              _Failure(
                error: switch (result.error) {
                  final ApiError e => e,
                  _ => const ApiError(code: 'UNKNOWN'),
                },
                onRetry: () => ref.invalidate(exerciseProvider(widget.id)),
              )
            else if (result.value case final exercise?)
              _Body(
                exercise: exercise,
                busy: _busy,
                onDuplicate: _duplicate,
                onDelete: _delete,
              )
            else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.error, required this.onRetry});

  final ApiError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notFound = error.code == 'EXERCISE_NOT_FOUND';
    return Column(
      children: [
        const SizedBox(height: 32),
        Icon(
          notFound ? Icons.search_off : Icons.cloud_off_outlined,
          size: 40,
          color: AppTokens.textSubtle,
        ),
        const SizedBox(height: 12),
        Text(notFound ? l.exerciseNotFound : errorMessage(l, error)),
        const SizedBox(height: 16),
        if (!notFound) OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.exercise,
    required this.busy,
    required this.onDuplicate,
    required this.onDelete,
  });

  final Exercise exercise;
  final bool busy;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final equipment = exercise.equipment;
    final mine = exercise.scope == ExerciseScope.mine;
    final instructions = exercise.instructions.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              label: Text(muscleGroupLabel(l, exercise.primaryMuscleGroup)),
              backgroundColor: AppTokens.accentSurface,
              side: BorderSide.none,
            ),
            for (final m in exercise.secondaryMuscleGroups)
              Chip(label: Text(muscleGroupLabel(l, m)), side: BorderSide.none),
            if (equipment != null)
              Chip(
                avatar: const Icon(Icons.fitness_center, size: 16),
                label: Text(equipmentLabel(l, equipment)),
                side: BorderSide.none,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (exercise.deleted)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTokens.surface2,
              border: Border.all(color: AppTokens.border),
              borderRadius: BorderRadius.circular(AppTokens.radius),
            ),
            child: Text(
              l.exerciseDeletedNote,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (mine) ...[
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => context.go(Routes.coachExerciseEdit(exercise.id)),
                  child: Text(l.exerciseEdit),
                ),
                OutlinedButton(
                  onPressed: busy ? null : onDelete,
                  child: Text(l.exerciseDelete),
                ),
              ] else
                FilledButton(
                  onPressed: busy ? null : onDuplicate,
                  child: Text(l.exerciseDuplicate),
                ),
            ],
          ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTokens.surface,
                border: Border.all(color: AppTokens.border),
                borderRadius: BorderRadius.circular(AppTokens.radius),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.fitness_center,
                    size: 40,
                    color: AppTokens.textSubtle,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.exerciseNoMedia,
                    style: const TextStyle(color: AppTokens.textSubtle),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            instructions.isEmpty ? l.exerciseNoInstructions : instructions,
            style: TextStyle(
              height: 1.5,
              color: instructions.isEmpty
                  ? AppTokens.textSubtle
                  : AppTokens.text,
            ),
          ),
        ),
      ],
    );
  }
}
