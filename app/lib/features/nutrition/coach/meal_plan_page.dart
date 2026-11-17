import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../foods/nutrition_format.dart';
import '../meal_plans/meal_day_view.dart';
import '../meal_plans/meal_plans_repository.dart';
import '../meal_plans/plan_details_dialog.dart';
import 'assign_meal_plan_dialog.dart';
import 'nutrition_tabs.dart';

const _maxDays = 14;

/// One meal-plan template: day chips, the selected day read-only, and the
/// day actions (edit, duplicate, delete).
class MealPlanPage extends ConsumerStatefulWidget {
  const MealPlanPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<MealPlanPage> createState() => _MealPlanPageState();
}

class _MealPlanPageState extends ConsumerState<MealPlanPage> {
  int _selected = 0;
  bool _busy = false;

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _fail(Object e) {
    final l = AppLocalizations.of(context);
    _snack(
      errorMessage(l, e is ApiError ? e : const ApiError(code: 'UNKNOWN')),
    );
  }

  void _refresh() {
    ref.invalidate(mealPlanProvider(widget.id));
    ref.invalidate(mealPlanListProvider);
  }

  /// Runs a day operation; [select] picks the day to show from the result.
  Future<void> _run(
    Future<MealPlan> Function(MealPlansRepository repo) op,
    int Function(MealPlan plan) select,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final plan = await op(ref.read(mealPlansRepositoryProvider));
      if (!mounted) return;
      setState(() => _selected = select(plan));
      _refresh();
    } catch (e) {
      if (mounted) _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addDay() =>
      _run((r) => r.addDay(widget.id), (p) => p.cycleDays - 1);

  Future<void> _duplicateDay(int i) => _run(
    (r) => r.duplicateDay(widget.id, i),
    // The server appends the copy as the last day.
    (p) => p.cycleDays - 1,
  );

  Future<void> _deleteDay(int i) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.mealPlanDeleteDay,
      body: l.mealPlanDeleteDayConfirm(i + 1),
      confirmLabel: l.mealPlanDeleteDay,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(
      (r) => r.deleteDay(widget.id, i),
      (p) => _selected.clamp(0, p.cycleDays - 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(mealPlanProvider(widget.id));
    final plan = result.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const NutritionTabs(location: Routes.coachMealPlans),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: plan != null
                    ? _content(context, l, plan)
                    : result.hasError
                    ? ListMessage(
                        icon: Icons.error_outline,
                        title: l.mealPlansLoadError,
                        action: OutlinedButton(
                          onPressed: () =>
                              ref.invalidate(mealPlanProvider(widget.id)),
                          child: Text(l.retry),
                        ),
                      )
                    : const ListCentered(child: CircularProgressIndicator()),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _content(BuildContext context, AppLocalizations l, MealPlan plan) {
    final index = _selected.clamp(0, plan.days.length - 1);
    final day = plan.days.isEmpty ? null : plan.days[index];
    final n = nutritionNumber(context);
    final description = plan.description?.trim() ?? '';
    final notes = day?.notes?.trim() ?? '';
    const muted = TextStyle(color: AppTokens.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l.mealPlanBackToList,
              onPressed: () => context.go(Routes.coachMealPlans),
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                plan.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              key: const Key('meal-plan-assign'),
              tooltip: l.planAssign,
              onPressed: () =>
                  showAssignMealPlanDialog(context, template: plan),
              icon: const Icon(Icons.person_add_alt_1_outlined),
            ),
            IconButton(
              tooltip: l.mealPlanEditDetails,
              onPressed: () => showPlanDetailsDialog(context, plan),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(description, style: muted),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < plan.days.length; i++)
              FilterChip(
                label: Text(l.mealPlanDayLabel(i + 1)),
                selected: i == index,
                onSelected: (_) => setState(() => _selected = i),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(l.mealPlanAddDay),
              onPressed: _busy || plan.days.length >= _maxDays ? null : _addDay,
            ),
          ],
        ),
        if (day != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTokens.surface,
              border: Border.all(color: AppTokens.border),
              borderRadius: BorderRadius.circular(AppTokens.radius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.mealPlanDayTotal, style: muted),
                const SizedBox(height: 2),
                Text(
                  '${n.format(day.totals.kcal)} kcal',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  macroLine(
                    l,
                    n,
                    protein: day.totals.proteinG.toDouble(),
                    carbs: day.totals.carbsG.toDouble(),
                    fat: day.totals.fatG.toDouble(),
                  ),
                  style: muted,
                ),
              ],
            ),
          ),
          if (notes.isNotEmpty) ...[const SizedBox(height: 12), Text(notes)],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _busy
                    ? null
                    : () => context.go(Routes.coachMealPlanDay(plan.id, index)),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l.mealPlanEditDay),
              ),
              OutlinedButton.icon(
                onPressed: _busy || plan.days.length >= _maxDays
                    ? null
                    : () => _duplicateDay(index),
                icon: const Icon(Icons.copy_outlined),
                label: Text(l.mealPlanDuplicateDay),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _deleteDay(index),
                icon: const Icon(Icons.delete_outline),
                label: Text(l.mealPlanDeleteDay),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MealDayView(day: day),
        ],
      ],
    );
  }
}
