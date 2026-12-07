import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time.dart';
import '../../client_profile/section_card.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../client_plans/client_meal_plans_repository.dart';
import '../diary/diary_repository.dart';

enum _Phase { upcoming, active, ended }

enum _Action { end, delete }

/// The client's dated meal plans on the coach's client page. [canWrite]
/// (false while the link is paused) hides End and Delete. The chip compares
/// the plan with the device date (a plan past its last day shows as Ended); the server enforces the real rules.
class ClientMealPlansCard extends ConsumerWidget {
  const ClientMealPlansCard({
    super.key,
    required this.clientId,
    required this.canWrite,
  });

  final String clientId;
  final bool canWrite;

  _Phase _phase(ClientMealPlan plan, DateTime today) {
    if (plan.status == ClientMealPlanStatus.ended) return _Phase.ended;
    if (dateOnly(plan.startDate).isAfter(today)) return _Phase.upcoming;
    // Plans never end by themselves, but one past its last day is over.
    return dateOnly(plan.endDate).isBefore(today)
        ? _Phase.ended
        : _Phase.active;
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    ClientMealPlan plan,
    _Action action,
  ) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          action == _Action.end
              ? l.clientMealPlanEndConfirm(plan.name)
              : l.clientMealPlanDeleteConfirm(plan.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              action == _Action.end
                  ? l.clientMealPlanEnd
                  : l.clientMealPlanDelete,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // Captured before the awaits: the card may be gone when they finish.
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context);
    final repo = container.read(clientMealPlansRepositoryProvider);
    try {
      if (action == _Action.end) {
        await repo.end(clientId, plan.id);
      } else {
        await repo.delete(clientId, plan.id);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            action == _Action.end
                ? l.clientMealPlanEndedSnack
                : l.clientMealPlanDeletedSnack,
          ),
        ),
      );
    } catch (e) {
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, error))));
    }
    // Also after a failure: the plan may have changed under us.
    container.invalidate(clientMealPlansProvider(clientId));
    container.invalidate(mealDayRangeProvider);
    container.invalidate(clientMealDayProvider);
    container.invalidate(diaryDayProvider);
    container.invalidate(diaryRangeProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final today = dateOnly(ref.watch(nowProvider)());
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM yyyy', locale);
    return SectionCard.async<List<ClientMealPlan>>(
      title: l.clientMealPlansTitle,
      value: ref.watch(clientMealPlansProvider(clientId)),
      onRetry: () => ref.invalidate(clientMealPlansProvider(clientId)),
      data: (plans) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plans.isEmpty)
            Text(
              l.clientMealPlansEmpty,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          for (final plan in plans)
            _PlanRow(
              key: Key('meal-plan-${plan.id}'),
              plan: plan,
              range: l.clientMealPlanDates(
                day.format(plan.startDate),
                day.format(plan.endDate),
              ),
              phase: _phase(plan, today),
              canWrite: canWrite,
              onAction: (a) => _run(context, ref, plan, a),
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(Routes.coachClientMeals(clientId)),
            child: Text(l.clientMealPlansViewDays),
          ),
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    super.key,
    required this.plan,
    required this.range,
    required this.phase,
    required this.canWrite,
    required this.onAction,
  });

  final ClientMealPlan plan;
  final String range;
  final _Phase phase;
  final bool canWrite;
  final ValueChanged<_Action> onAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = switch (phase) {
      _Phase.active => _Action.end,
      _Phase.upcoming => _Action.delete,
      _Phase.ended => null,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(range, style: const TextStyle(color: AppTokens.textMuted)),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.surface3,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              child: Text(
                switch (phase) {
                  _Phase.upcoming => l.clientMealPlanUpcoming,
                  _Phase.active => l.clientMealPlanActive,
                  _Phase.ended => l.clientMealPlanEnded,
                },
                style: const TextStyle(
                  color: AppTokens.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (canWrite && action != null)
            PopupMenuButton<_Action>(
              key: Key('meal-plan-menu-${plan.id}'),
              onSelected: onAction,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: action,
                  child: Text(
                    action == _Action.end
                        ? l.clientMealPlanEnd
                        : l.clientMealPlanDelete,
                  ),
                ),
              ],
            )
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }
}
