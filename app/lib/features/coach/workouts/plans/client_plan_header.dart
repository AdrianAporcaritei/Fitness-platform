import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'client_plan_dates.dart';
import 'plan_phase_chip.dart';

/// A client plan that cannot be changed: it has ended, or the client's
/// relationship is paused.
bool isClientPlanReadOnly(WorkoutPlan plan) =>
    plan.clientId != null &&
    (plan.status == WorkoutPlanStatus.ended ||
        plan.relationshipStatus != CurrentRelationshipStatus.active);

/// Client name, date range and phase of a client plan, with the banner that
/// says why a read-only plan is read-only.
class ClientPlanHeader extends StatelessWidget {
  const ClientPlanHeader({super.key, required this.plan, required this.today});

  final WorkoutPlan plan;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final start = plan.startDate;
    final ended = plan.status == WorkoutPlanStatus.ended;
    final banner = ended
        ? l.planEndedBanner
        : plan.relationshipStatus != CurrentRelationshipStatus.active
        ? l.planPausedBanner
        : null;
    final name = [
      plan.clientFirstName,
      plan.clientLastName,
    ].whereType<String>().join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(name, style: Theme.of(context).textTheme.bodyMedium!.muted),
            if (start != null) ...[
              Text(
                '${DateFormat('d MMM', locale).format(start)} – '
                '${DateFormat('d MMM yyyy', locale).format(planEndDate(start, plan.weeks))}',
                style: Theme.of(context).textTheme.bodyMedium!.subtle,
              ),
              PlanPhaseChip(
                planPhase(
                  start: start,
                  weeks: plan.weeks,
                  ended: ended,
                  today: today,
                ),
              ),
            ],
          ],
        ),
        if (banner != null) ...[
          const SizedBox(height: 8),
          Container(
            key: const Key('plan-banner'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTokens.surface,
              border: Border.all(color: AppTokens.border),
              borderRadius: BorderRadius.circular(AppTokens.radius),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, size: 18, color: AppTokens.info),
                const SizedBox(width: 8),
                Expanded(child: Text(banner)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Change start… / End plan… / Delete plan…; null when there is nothing to
/// offer (paused client).
Widget? clientPlanMenu(
  BuildContext context,
  WorkoutPlan plan, {
  required bool enabled,
  required VoidCallback onChangeStart,
  required VoidCallback onEnd,
  required VoidCallback onDelete,
}) {
  if (plan.relationshipStatus != CurrentRelationshipStatus.active) return null;
  final l = AppLocalizations.of(context);
  final active = plan.status == WorkoutPlanStatus.active;
  return PopupMenuButton<void>(
    key: const Key('plan-client-menu'),
    enabled: enabled,
    icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
    itemBuilder: (_) => [
      if (active) ...[
        PopupMenuItem(onTap: onChangeStart, child: Text(l.planChangeStart)),
        PopupMenuItem(onTap: onEnd, child: Text(l.planEnd)),
      ],
      PopupMenuItem(
        onTap: onDelete,
        child: Text(
          l.planDelete,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(color: AppTokens.errorText),
        ),
      ),
    ],
  );
}
