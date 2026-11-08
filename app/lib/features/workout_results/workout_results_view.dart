import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/star_rating.dart';
import '../coach/workouts/library/workout_labels.dart';
import 'set_text.dart';
import 'workout_results.dart';

/// Read-only results of a workout: effort, stars and the client's note (or
/// skip reason), then per exercise each set as "planned → actual", with
/// "Not done" for a set the client did not tick. Shared by client and coach.
class WorkoutResultsView extends StatelessWidget {
  const WorkoutResultsView({super.key, required this.results});

  final WorkoutResults results;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = results;
    final note = r.clientNotes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.perceivedExertion != null || r.rating != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (r.perceivedExertion != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt, size: 18, color: AppTokens.accent),
                      const SizedBox(width: 4),
                      Text(l.resultsEffort(r.perceivedExertion!)),
                    ],
                  ),
                if (r.rating != null) StarRating(value: r.rating),
              ],
            ),
          ),
        if (note != null && note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _Note(
              label: r.status == WorkoutStatus.skipped
                  ? l.resultsSkipReason
                  : l.resultsNote,
              text: note,
            ),
          ),
        for (final e in r.exercises)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ExerciseResults(exercise: e),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppTokens.surface2,
      border: Border.all(color: AppTokens.border),
      borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTokens.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(text),
      ],
    ),
  );
}

class _ExerciseResults extends StatelessWidget {
  const _ExerciseResults({required this.exercise});

  final ResultExercise exercise;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = exercise;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(
          color: e.supersetGroup != null ? AppTokens.accent : AppTokens.border,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    e.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (e.supersetGroup != null)
                  Text(
                    l.workoutSuperset,
                    style: const TextStyle(
                      color: AppTokens.accent,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            for (var i = 0; i < e.sets.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _SetResult(number: i + 1, set: e.sets[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _SetResult extends StatelessWidget {
  const _SetResult({required this.number, required this.set});

  final int number;
  final ResultSet set;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = set;
    const muted = TextStyle(color: AppTokens.textMuted, fontSize: 13);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(width: 20, child: Text('$number', style: muted)),
        Text(setTypeLabel(l, s.setType), style: muted),
        Text(setValuesText(l, s.plannedReps, s.plannedWeightKg, s.plannedRpe)),
        const Icon(Icons.arrow_forward, size: 14, color: AppTokens.textMuted),
        if (s.done && s.actualReps != null)
          Text(
            setValuesText(l, s.actualReps!, s.actualWeightKg, s.actualRpe),
            style: const TextStyle(
              color: AppTokens.success,
              fontWeight: FontWeight.w600,
            ),
          )
        else if (s.done)
          const Icon(Icons.check, size: 16, color: AppTokens.success)
        else
          Text(
            l.resultsNotDone,
            style: const TextStyle(color: AppTokens.textSubtle),
          ),
      ],
    );
  }
}
