import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../workouts_tabs.dart';

/// Placeholder; replaced by the workout list in Task 7.
class WorkoutsPage extends StatelessWidget {
  const WorkoutsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      WorkoutsTabs(location: Routes.coachWorkoutLibrary),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).workoutsTabWorkouts),
    ],
  );
}
