import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../client_plans/meal_day_screen.dart';

/// The client's Meals page: their meal plan day, with a link to their foods.
/// [date] comes from `?date=yyyy-MM-dd`; null shows today.
class ClientMealsPage extends ConsumerWidget {
  const ClientMealsPage({super.key, this.date});

  final DateTime? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final clientId = auth is SignedIn ? auth.user.id : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.clientNavMeals,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                if (clientId != null)
                  MealDayScreen(
                    asCoach: false,
                    clientId: clientId,
                    date: date,
                    onDateChanged: (d) =>
                        context.go('${Routes.meals}?date=${isoDate(d)}'),
                    headerAction: TextButton.icon(
                      onPressed: () => context.go(Routes.myFoods),
                      icon: const Icon(Icons.restaurant_menu),
                      label: Text(l.myFoodsTitle),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
