import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/library/workout_labels.dart';
import '../../workout_results/set_text.dart';

/// "60 kg × 8, 8, 7" when every set had the same weight, else each set as
/// "60 kg × 8"; bodyweight sets are just their reps.
String lastTimeText(AppLocalizations l, LastTime last) {
  String kg(num w) => '${numText(w)} ${l.workoutWeight}';
  final weights = last.sets.map((s) => s.weightKg).toSet();
  if (weights.length == 1 && weights.first != null) {
    return '${kg(weights.first!)} × ${last.sets.map((s) => s.reps).join(', ')}';
  }
  return last.sets
      .map(
        (s) =>
            s.weightKg == null ? '${s.reps}' : '${kg(s.weightKg!)} × ${s.reps}',
      )
      .join(', ');
}

/// One exercise of the client's workout: name (with a superset label), the
/// coach's notes, rest and "Last time", then [children] (the set rows).
class ClientExerciseCard extends StatelessWidget {
  const ClientExerciseCard({
    super.key,
    required this.exercise,
    required this.children,
  });

  final ClientWorkoutExerciseResponse exercise;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = exercise;
    final grouped = e.supersetGroup != null;
    const muted = TextStyle(color: AppTokens.textMuted, fontSize: 13);
    final last = e.lastTime;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(
          color: grouped ? AppTokens.accent : AppTokens.border,
        ),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (grouped)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.link, size: 14, color: AppTokens.accent),
                    const SizedBox(width: 4),
                    Text(
                      l.workoutSuperset,
                      style: const TextStyle(
                        color: AppTokens.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              e.exerciseName,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (e.coachNotes case final notes? when notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  notes,
                  style: muted.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            if (e.restSeconds != null || last != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    if (e.restSeconds != null)
                      Text(l.clientRest(e.restSeconds!), style: muted),
                    if (last != null && last.sets.isNotEmpty)
                      Text(
                        l.clientLastTime(lastTimeText(l, last)),
                        style: muted,
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// A planned set in the preview: number, type and "8 × 60 kg · RPE 8".
class PlannedSetRow extends StatelessWidget {
  const PlannedSetRow({super.key, required this.set});

  final ClientWorkoutSetResponse set;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = set;
    const muted = TextStyle(color: AppTokens.textMuted, fontSize: 13);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          SizedBox(width: 24, child: Text('${s.setNumber}', style: muted)),
          SizedBox(
            width: 96,
            child: Text(setTypeLabel(l, s.setType), style: muted),
          ),
          Expanded(
            child: Text(
              setValuesText(l, s.plannedReps, s.plannedWeightKg, s.plannedRpe),
            ),
          ),
        ],
      ),
    );
  }
}
