import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/ui/status_badge.dart';
import 'client_plan_dates.dart';

/// The phase of a client plan as a status badge.
class PlanPhaseChip extends StatelessWidget {
  const PlanPhaseChip(this.phase, {super.key});

  final PlanPhase phase;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = switch (phase) {
      PlanPhase.upcoming => l.planPhaseUpcoming,
      PlanPhase.current => l.planPhaseCurrent,
      PlanPhase.finished => l.planPhaseFinished,
      PlanPhase.ended => l.planPhaseEnded,
    };
    return StatusBadge(switch (phase) {
      PlanPhase.upcoming => StatusKind.info,
      PlanPhase.current => StatusKind.success,
      PlanPhase.finished || PlanPhase.ended => StatusKind.neutral,
    }, label);
  }
}
