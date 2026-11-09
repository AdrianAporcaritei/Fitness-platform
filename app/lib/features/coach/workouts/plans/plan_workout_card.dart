import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/star_rating.dart';

/// A compact card for a workout on a plan day: name, exercise count and a menu
/// (Edit, Move to…, Remove). Tapping it opens the workout.
class PlanWorkoutCard extends StatelessWidget {
  const PlanWorkoutCard({
    super.key,
    required this.workout,
    required this.enabled,
    required this.onOpen,
    required this.onMove,
    required this.onRemove,
    this.readOnly = false,
  });

  final PlanWorkoutSummary workout;
  final bool enabled;
  final VoidCallback onOpen;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  /// No menu (ended plan, paused client). A workout that is not `PLANNED` has
  /// a status icon instead of a menu either way.
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppTokens.radius);
    return Material(
      color: workout.missed ? AppTokens.surface3 : AppTokens.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: workout.missed ? AppTokens.accent : AppTokens.border,
        ),
        borderRadius: radius,
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: enabled ? onOpen : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 0, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.workoutExerciseCount(workout.exerciseCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTokens.textMuted,
                      ),
                    ),
                    if (workout.missed || workout.rating != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (workout.missed)
                              Text(
                                l.workoutStatusMissed,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTokens.accent,
                                ),
                              ),
                            if (workout.rating != null)
                              StarRating(value: workout.rating, size: 12),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (workout.status != WorkoutStatus.planned)
                _statusIcon(l)
              else if (!readOnly)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: PopupMenuButton<void>(
                    enabled: enabled,
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppTokens.textMuted,
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(onTap: onOpen, child: Text(l.edit)),
                      PopupMenuItem(onTap: onMove, child: Text(l.planMoveTo)),
                      PopupMenuItem(
                        onTap: onRemove,
                        child: Text(
                          l.planRemove,
                          style: const TextStyle(color: AppTokens.errorText),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusIcon(AppLocalizations l) {
    final (icon, label, color) = switch (workout.status) {
      WorkoutStatus.completed => (
        Icons.check_circle,
        l.workoutStatusCompleted,
        AppTokens.success,
      ),
      WorkoutStatus.inProgress => (
        Icons.play_circle,
        l.workoutStatusInProgress,
        AppTokens.accent,
      ),
      _ => (Icons.skip_next, l.workoutStatusSkipped, AppTokens.textMuted),
    };
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Tooltip(
        message: label,
        child: Icon(icon, size: 18, color: color, semanticLabel: label),
      ),
    );
  }
}
