import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';

/// The tab bar at the top of the coach's Nutrition section. Foods and Recipes;
/// meal plans join it in a later slice.
class NutritionTabs extends StatelessWidget {
  const NutritionTabs({super.key, required this.location});

  /// The current path, used to select the tab.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final selected = location.startsWith(Routes.coachFoods)
        ? 0
        : location.startsWith(Routes.coachRecipes)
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
        onTap: (i) =>
            context.go(i == 0 ? Routes.coachFoods : Routes.coachRecipes),
        tabs: [
          Tab(text: l.nutritionTabFoods),
          Tab(text: l.nutritionTabRecipes),
        ],
      ),
    );
  }
}
