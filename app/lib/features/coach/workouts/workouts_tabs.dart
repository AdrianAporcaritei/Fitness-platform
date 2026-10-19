import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';

/// The tab bar at the top of the Workouts section. Only the exercise
/// library exists for now.
class WorkoutsTabs extends StatelessWidget {
  const WorkoutsTabs({super.key, required this.location});

  /// The current path, used to select the tab.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = location.startsWith(Routes.coachExercises) ? 0 : -1;
    return DefaultTabController(
      key: ValueKey(selected),
      length: 1,
      initialIndex: selected < 0 ? 0 : selected,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: selected < 0 ? Colors.transparent : null,
        onTap: (_) => context.go(Routes.coachExercises),
        tabs: [Tab(text: l.workoutsTabExercises)],
      ),
    );
  }
}
