import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../client_profile/section_card.dart';
import '../client_plans/client_meal_plans_repository.dart';
import '../diary/diary_repository.dart';
import '../foods/nutrition_format.dart';
import 'manual_target_dialog.dart';
import 'nutrition_targets_repository.dart';
import 'target_calculator_dialog.dart';

/// History rows shown before "Show all".
const _historyLimit = 5;

/// The client's current nutrition target on the profile page. A coach also
/// sees the history; [canWrite] (ACTIVE link) adds Calculate and Set
/// manually. A client sees the current target only, and no card without one.
class NutritionTargetCard extends ConsumerWidget {
  const NutritionTargetCard({
    super.key,
    required this.clientId,
    required this.isCoach,
    required this.canWrite,
  });

  final String clientId;
  final bool isCoach;
  final bool canWrite;

  Future<void> _open(
    BuildContext context,
    Future<bool> Function(BuildContext, String) show,
  ) async {
    final container = ProviderScope.containerOf(context);
    final saved = await show(context, clientId);
    if (!saved) return;
    container.invalidate(nutritionTargetsProvider(clientId));
    // Meal and diary days show the target; the families are keyed by
    // (client, date), so every loaded day is reloaded.
    container
      ..invalidate(clientMealDayProvider)
      ..invalidate(diaryDayProvider)
      ..invalidate(diaryRangeProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(nutritionTargetsProvider(clientId));
    if (!isCoach && (value.value?.isEmpty ?? !value.hasError)) {
      return const SizedBox.shrink();
    }
    return SectionCard.async<List<NutritionTarget>>(
      title: l.nutritionTargetTitle,
      value: value,
      onRetry: () => ref.invalidate(nutritionTargetsProvider(clientId)),
      data: (items) => _Body(
        items: items,
        isCoach: isCoach,
        actions: isCoach && canWrite
            ? Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => _open(context, showTargetCalculatorDialog),
                    child: Text(l.nutritionTargetCalculate),
                  ),
                  OutlinedButton(
                    onPressed: () => _open(context, showManualTargetDialog),
                    child: Text(l.nutritionTargetSetManually),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({
    required this.items,
    required this.isCoach,
    required this.actions,
  });

  final List<NutritionTarget> items;
  final bool isCoach;
  final Widget? actions;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = widget.items;
    const muted = TextStyle(color: AppTokens.textMuted);
    final history = items.skip(1).toList();
    final rows = _showAll ? history : history.take(_historyLimit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (items.isEmpty)
          Text(l.nutritionTargetEmpty, style: muted)
        else ...[
          _Current(target: items.first),
          if (widget.isCoach && history.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l.nutritionTargetHistory,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            for (final target in rows) _HistoryRow(target: target),
            if (!_showAll && history.length > _historyLimit)
              TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text(l.nutritionTargetShowAll),
              ),
          ],
        ],
        if (widget.actions != null) ...[
          const SizedBox(height: 12),
          widget.actions!,
        ],
      ],
    );
  }
}

String _macros(BuildContext context, NutritionTarget t) {
  final n = nutritionNumber(context);
  return AppLocalizations.of(context).nutritionTargetMacros(
    n.format(t.proteinG),
    n.format(t.carbsG),
    n.format(t.fatG),
  );
}

DateFormat _dateFormat(BuildContext context) =>
    DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());

class _Current extends StatelessWidget {
  const _Current({required this.target});

  final NutritionTarget target;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l.nutritionTargetKcal(target.kcal),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            _OriginChip(origin: target.origin),
          ],
        ),
        Text(_macros(context, target)),
        Text(
          l.nutritionTargetSince(_dateFormat(context).format(target.validFrom)),
          style: const TextStyle(color: AppTokens.textMuted),
        ),
      ],
    );
  }
}

class _OriginChip extends StatelessWidget {
  const _OriginChip({required this.origin});

  final NutritionTargetOrigin origin;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Chip(
      key: const Key('nutritionTargetChip'),
      label: Text(
        origin == NutritionTargetOrigin.calculated
            ? l.nutritionTargetCalculated
            : l.nutritionTargetManual,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.target});

  final NutritionTarget target;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final date = _dateFormat(context);
    final to = target.validTo;
    return Padding(
      key: const Key('nutritionTargetRow'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 12,
        children: [
          Text(
            to == null
                ? l.nutritionTargetSince(date.format(target.validFrom))
                : l.nutritionTargetRange(
                    date.format(target.validFrom),
                    date.format(to),
                  ),
            style: const TextStyle(color: AppTokens.textMuted),
          ),
          Text(l.nutritionTargetKcal(target.kcal)),
          Text(_macros(context, target)),
        ],
      ),
    );
  }
}
