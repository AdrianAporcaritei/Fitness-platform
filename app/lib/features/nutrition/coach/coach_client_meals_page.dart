import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../client_profile/client_profile_repository.dart';
import '../client_plans/meal_day_screen.dart';

/// A client's meal days as the coach sees them. [date] comes from
/// `?date=yyyy-MM-dd`; null shows the client's today.
class CoachClientMealsPage extends ConsumerWidget {
  const CoachClientMealsPage({super.key, required this.clientId, this.date});

  final String clientId;
  final DateTime? date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(clientSummaryProvider(clientId)).value;
    final name = summary == null
        ? null
        : '${summary.firstName} ${summary.lastName}';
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.go(Routes.coachClient(clientId)),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: Text(l.coachClientMealsBack),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTokens.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name == null
                      ? l.clientNavMeals
                      : l.coachClientMealsTitle(name),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                MealDayScreen(
                  asCoach: true,
                  clientId: clientId,
                  date: date,
                  onDateChanged: (d) =>
                      context.go(Routes.coachClientMeals(clientId, date: d)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
