import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';

/// The client's Meals entry. Until the day screen exists it shows that no
/// plan is assigned yet and links to the client's own foods.
class ClientMealsPage extends StatelessWidget {
  const ClientMealsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.clientNavMeals,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.go(Routes.myFoods),
                      icon: const Icon(Icons.restaurant_menu),
                      label: Text(l.myFoodsTitle),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 48,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.surface,
                    border: Border.all(color: AppTokens.border),
                    borderRadius: BorderRadius.circular(AppTokens.radius),
                  ),
                  child: Text(
                    l.mealsNoPlan,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTokens.textMuted),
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
