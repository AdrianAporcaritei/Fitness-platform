import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';

/// The tab bar at the top of the coach's Nutrition section. Only Foods for
/// now; recipes and meal plans join it in later slices.
class NutritionTabs extends StatelessWidget {
  const NutritionTabs({super.key, required this.location});

  /// The current path, used to select the tab.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = location.startsWith(Routes.coachFoods) ? 0 : -1;
    return DefaultTabController(
      key: ValueKey(selected),
      length: 1,
      initialIndex: 0,
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: selected < 0 ? Colors.transparent : null,
        onTap: (_) => context.go(Routes.coachFoods),
        tabs: [Tab(text: l.nutritionTabFoods)],
      ),
    );
  }
}
