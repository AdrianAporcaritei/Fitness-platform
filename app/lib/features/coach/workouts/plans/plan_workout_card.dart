import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';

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
  });

  final PlanWorkoutSummary workout;
  final bool enabled;
  final VoidCallback onOpen;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppTokens.radius);
    return Material(
      color: AppTokens.surface,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTokens.border),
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
                  ],
                ),
              ),
              SizedBox(
                width: 28,
                height: 28,
                child: PopupMenuButton<void>(
                  enabled: enabled,
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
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
}
