import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/text_styles.dart';
import '../../core/ui/status_badge.dart';
import '../../core/widgets/confirm_dialog.dart';
import 'client_profile_repository.dart';
import 'goal_form_dialog.dart';
import 'profile_labels.dart';
import 'section_card.dart';
import 'status_change.dart';

/// The client's goals, in the order the server returns them. [canWrite] shows
/// the Add button; each goal's own flags decide its Edit / close buttons.
class GoalsSection extends ConsumerStatefulWidget {
  const GoalsSection({
    super.key,
    required this.clientId,
    required this.canWrite,
  });

  final String clientId;
  final bool canWrite;

  @override
  ConsumerState<GoalsSection> createState() => _GoalsSectionState();
}

class _GoalsSectionState extends ConsumerState<GoalsSection> {
  final _busy = <String>{};

  void _reload() => ref.invalidate(goalsProvider(widget.clientId));

  /// For callbacks that may run after the page was left.
  void _reloadIfMounted() {
    if (mounted) _reload();
  }

  /// Reloads whether or not the dialog saved: a failed save (closed, deleted
  /// or someone else's goal) means the list on screen is stale.
  Future<void> _open(Goal? initial) async {
    await GoalFormDialog.show(
      context,
      clientId: widget.clientId,
      initial: initial,
    );
    _reloadIfMounted();
  }

  Future<void> _close(Goal goal, GoalStatus status) async {
    final l = AppLocalizations.of(context);
    final achieved = status == GoalStatus.achieved;
    final label = achieved ? l.goalMarkAchieved : l.goalAbandon;
    final confirmed = await showConfirmDialog(
      context,
      title: achieved ? l.goalAchieveConfirmTitle : l.goalAbandonConfirmTitle,
      body: l.goalCloseConfirmBody,
      confirmLabel: label,
      cancelLabel: l.cancel,
      destructive: !achieved,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy.add(goal.id));
    await runStatusChange(
      context,
      change: () => ref
          .read(clientProfileRepositoryProvider)
          .closeGoal(widget.clientId, goal.id, status),
      reload: _reloadIfMounted,
    );
    if (mounted) setState(() => _busy.remove(goal.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SectionCard.async<List<Goal>>(
      title: l.goalsSectionTitle,
      action: widget.canWrite
          ? TextButton(onPressed: () => _open(null), child: Text(l.addGoal))
          : null,
      value: ref.watch(goalsProvider(widget.clientId)),
      onRetry: _reload,
      data: (goals) => goals.isEmpty
          ? Text(
              l.goalsEmpty,
              style: Theme.of(context).textTheme.bodyMedium!.muted,
            )
          : Column(
              children: [
                for (final (i, goal) in goals.indexed) ...[
                  if (i > 0) const Divider(height: 24),
                  _GoalTile(
                    goal,
                    busy: _busy.contains(goal.id),
                    onEdit: () => _open(goal),
                    onClose: (status) => _close(goal, status),
                  ),
                ],
              ],
            ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile(
    this.goal, {
    required this.busy,
    required this.onEdit,
    required this.onClose,
  });

  final Goal goal;
  final bool busy;
  final VoidCallback onEdit;
  final ValueChanged<GoalStatus> onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale);
    final unit = goal.unit == null ? null : goalUnitLabel(l, goal.unit!);
    final start = goal.startValue;
    final target = goal.targetValue;
    final targetDate = goal.targetDate;
    final description = goal.description;
    final active = goal.status == GoalStatus.active;
    final muted = active ? null : AppTokens.textMuted;
    final textTheme = Theme.of(context).textTheme;
    final meta = textTheme.bodySmall!.subtle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              goalTypeLabel(l, goal.type),
              style: textTheme.titleSmall!.copyWith(color: muted),
            ),
            if (!active)
              StatusBadge(
                goal.status == GoalStatus.achieved
                    ? StatusKind.success
                    : StatusKind.neutral,
                goalStatusLabel(l, goal.status),
              ),
          ],
        ),
        if (description != null && description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            description,
            style: textTheme.bodyMedium!.copyWith(color: muted),
          ),
        ],
        if (start != null && target != null && unit != null) ...[
          const SizedBox(height: 4),
          Text(
            '${number.format(start)} $unit → ${number.format(target)} $unit',
            style: textTheme.bodyMedium!.copyWith(color: muted),
          ),
        ],
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          children: [
            Text(authorLabel(l, goal.setBy), style: meta),
            if (targetDate != null)
              Text(
                l.goalTargetDate(DateFormat.yMMMd(locale).format(targetDate)),
                style: meta,
              ),
          ],
        ),
        if (goal.canEdit || goal.canChangeStatus)
          Wrap(
            spacing: 8,
            children: [
              if (goal.canEdit)
                TextButton(
                  onPressed: busy ? null : onEdit,
                  child: Text(l.edit),
                ),
              if (goal.canChangeStatus) ...[
                TextButton(
                  onPressed: busy ? null : () => onClose(GoalStatus.achieved),
                  child: Text(l.goalMarkAchieved),
                ),
                TextButton(
                  onPressed: busy ? null : () => onClose(GoalStatus.abandoned),
                  child: Text(l.goalAbandon),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
