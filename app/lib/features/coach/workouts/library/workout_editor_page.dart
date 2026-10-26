import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../workouts_tabs.dart';

/// Placeholder; replaced by the workout editor in Task 9. [id] is null for a
/// new workout.
class WorkoutEditorPage extends StatelessWidget {
  const WorkoutEditorPage({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      WorkoutsTabs(location: Routes.coachWorkoutLibrary),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).workoutNewTitle),
    ],
  );
}
