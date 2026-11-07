import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';

/// The tab bar at the top of the Workouts section: the workout library, the
/// plans, the exercise library and the calendar.
class WorkoutsTabs extends StatelessWidget {
  const WorkoutsTabs({super.key, required this.location, this.calendarTarget});

  /// The current path, used to select the tab.
  final String location;

  /// Where the Calendar tab goes when not the plain calendar (the booking
  /// editor passes the calendar view it came from).
  final Uri? calendarTarget;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = location.startsWith(Routes.coachWorkoutLibrary)
        ? 0
        : location.startsWith(Routes.coachPlans)
        ? 1
        : location.startsWith(Routes.coachExercises)
        ? 2
        : location.startsWith(Routes.coachCalendar)
        ? 3
        : -1;
    return DefaultTabController(
      key: ValueKey(selected),
      length: 4,
      initialIndex: selected < 0 ? 0 : selected,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: selected < 0 ? Colors.transparent : null,
        onTap: (i) => context.go(switch (i) {
          0 => Routes.coachWorkoutLibrary,
          1 => Routes.coachPlans,
          2 => Routes.coachExercises,
          _ => calendarTarget?.toString() ?? Routes.coachCalendar,
        }),
        tabs: [
          Tab(text: l.workoutsTabWorkouts),
          Tab(text: l.workoutsTabPlans),
          Tab(text: l.workoutsTabExercises),
          Tab(text: l.workoutsTabCalendar),
        ],
      ),
    );
  }
}
