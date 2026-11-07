import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import 'client_plan_dates.dart';

/// The phase of a client plan as a small chip.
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
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      side: BorderSide(
        color: phase == PlanPhase.current
            ? Theme.of(context).colorScheme.primary
            : AppTokens.border,
      ),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}
