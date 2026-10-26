import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';

/// The tab bar at the top of the Workouts section: the workout library and
/// the exercise library.
class WorkoutsTabs extends StatelessWidget {
  const WorkoutsTabs({super.key, required this.location});

  /// The current path, used to select the tab.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = location.startsWith(Routes.coachWorkoutLibrary)
        ? 0
        : location.startsWith(Routes.coachExercises)
        ? 1
        : -1;
    return DefaultTabController(
      key: ValueKey(selected),
      length: 2,
      initialIndex: selected < 0 ? 0 : selected,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: selected < 0 ? Colors.transparent : null,
        onTap: (i) => context.go(
          i == 0 ? Routes.coachWorkoutLibrary : Routes.coachExercises,
        ),
        tabs: [
          Tab(text: l.workoutsTabWorkouts),
          Tab(text: l.workoutsTabExercises),
        ],
      ),
    );
  }
}
