import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../library/library_workout_picker.dart';
import '../list_page_parts.dart';
import '../workouts_tabs.dart';
import '../calendar/calendar_dates.dart';
import '../../../../core/time.dart';
import 'client_plan_dates.dart';
import 'client_plan_header.dart';
import 'monday_picker.dart';
import 'move_workout_dialog.dart';
import 'plan_days.dart';
import 'assign_plan_dialog.dart';
import 'plan_details_dialog.dart';
import 'plan_grid.dart';
import 'plan_week_list.dart';
import 'plan_week_parts.dart';
import 'plans_repository.dart';

/// From this width the plan is a grid (weeks × Mon–Sun); below, a list of
/// week sections.
const planGridBreakpoint = 700.0;

/// One plan: its name and description, and its workouts arranged by week and
/// weekday. Every change answers with the whole plan, which is shown as is.
class PlanPage extends ConsumerStatefulWidget {
  const PlanPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends ConsumerState<PlanPage> {
  /// The plan returned by the last change, shown instead of [_base] (the
  /// loaded plan it replaced). When the provider loads a newer plan (e.g.
  /// invalidated elsewhere) that one is shown again.
  WorkoutPlan? _changed;
  WorkoutPlan? _base;

  /// One change at a time: while one runs every control is disabled.
  var _busy = false;

  @override
  void didUpdateWidget(PlanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _changed = _base = null;
  }

  WorkoutPlan? _shown(WorkoutPlan? loaded) {
    final changed = _changed;
    return changed != null && identical(_base, loaded) ? changed : loaded;
  }

  void _show(WorkoutPlan plan) {
    setState(() {
      _changed = plan;
      _base = ref.read(planProvider(widget.id)).value;
    });
    ref.invalidate(planListProvider);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs one change and shows the plan it returns. A failure is shown in a
  /// snackbar; when the plan is gone, back to the list.
  Future<bool> _run(
    Future<WorkoutPlan?> Function(PlansRepository) change,
  ) async {
    if (_busy) return false;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final plan = await change(ref.read(plansRepositoryProvider));
      if (mounted && plan != null) _show(plan);
      return true;
    } on ApiError catch (e) {
      if (!mounted) return false;
      _snack(errorMessage(l, e));
      if (e.code == 'WORKOUT_PLAN_NOT_FOUND') {
        ref.invalidate(planListProvider);
        context.go(_listRoute());
      } else {
        // The page may be stale (full day, removed workout): show the truth.
        ref.invalidate(planProvider(widget.id));
      }
    } catch (_) {
      if (mounted) _snack(errorMessage(l, const ApiError(code: 'UNKNOWN')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return false;
  }

  Future<void> _changeStart(WorkoutPlan plan) async {
    final current = plan.startDate;
    final picked = await pickMonday(
      context,
      initial: current ?? nextMonday(ref.read(nowProvider)()),
    );
    if (picked == null || !mounted) return;
    final ok = await _run((repo) => repo.changeStart(widget.id, picked));
    if (ok && mounted) ref.invalidate(planProvider(widget.id));
  }

  Future<void> _end() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.planEndTitle,
      body: l.planEndConfirm,
      confirmLabel: l.planEndAction,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await _run((repo) => repo.end(widget.id));
    if (ok && mounted) ref.invalidate(planProvider(widget.id));
  }

  Future<void> _deleteClientPlan(WorkoutPlan plan) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.planDeleteTitle,
      body: l.planDeleteBody(plan.name),
      confirmLabel: l.workoutDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await _run((repo) async {
      await repo.delete(widget.id);
      return null;
    });
    if (!ok || !mounted) return;
    ref.invalidate(planListProvider);
    context.go(_clientListRoute);
  }

  static const _clientListRoute = '${Routes.coachPlans}?kind=client';

  /// The list the plan belongs to: Clients for a client plan (as last
  /// loaded), Templates otherwise.
  String _listRoute() =>
      ref.read(planProvider(widget.id)).value?.clientId != null
      ? _clientListRoute
      : Routes.coachPlans;

  Future<void> _editDetails(WorkoutPlan plan) async {
    final saved = await showPlanDetailsDialog(context, plan: plan);
    if (saved != null && mounted) _show(saved);
  }

  Future<void> _assign(WorkoutPlan template) async {
    final assigned = await showAssignPlanDialog(context, template: template);
    if (assigned == null || !mounted) return;
    ref.invalidate(planListProvider);
    context.go(Routes.coachPlan(assigned.id));
  }

  Future<void> _add(int dayIndex) async {
    final workout = await showLibraryWorkoutPickerDialog(context);
    if (workout == null || !mounted) return;
    await _run(
      (repo) => repo.addWorkout(
        widget.id,
        libraryWorkoutId: workout.id,
        dayIndex: dayIndex,
      ),
    );
  }

  Future<void> _move(WorkoutPlan plan, PlanWorkoutSummary w) async {
    final to = await showMoveWorkoutDialog(
      context,
      weeks: plan.weeks,
      dayIndex: w.dayIndex,
    );
    if (to == null || !mounted) return;
    await _run((repo) => repo.moveWorkout(widget.id, w.id, to));
  }

  Future<void> _remove(PlanWorkoutSummary w) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.planRemoveTitle,
      body: l.planRemoveBody,
      confirmLabel: l.planRemove,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run((repo) => repo.removeWorkout(widget.id, w.id));
  }

  /// Asks first only when the week has workouts.
  Future<void> _deleteWeek(WorkoutPlan plan, int week) async {
    final l = AppLocalizations.of(context);
    final hasWorkouts = plan.workouts.any((w) => planWeek(w.dayIndex) == week);
    if (hasWorkouts) {
      final confirmed = await showConfirmDialog(
        context,
        title: l.planDeleteWeekTitle(week),
        body: l.planDeleteWeekBody,
        confirmLabel: l.workoutDelete,
        cancelLabel: l.cancel,
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    await _run((repo) => repo.deleteWeek(widget.id, week));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(planProvider(widget.id));
    final plan = _shown(result.value);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= planGridBreakpoint;
        final gutter = wide ? 32.0 : 16.0;
        final padding = EdgeInsets.fromLTRB(gutter, 16, gutter, 32);
        if (plan == null) {
          return ListView(
            padding: padding,
            children: [
              _topBar(l),
              if (result.hasError && !result.isLoading)
                _failure(l, result.error)
              else
                const ListCentered(child: CircularProgressIndicator()),
            ],
          );
        }
        final actions = PlanActions(
          enabled: !_busy,
          onAdd: _add,
          onOpen: (id) => context.go(
            plan.clientId == null
                ? Routes.coachPlanWorkout(widget.id, id)
                : Routes.coachBooking(id, planId: widget.id),
          ),
          onMove: (w) => _move(plan, w),
          onRemove: _remove,
          onDuplicateWeek: (week) =>
              _run((repo) => repo.duplicateWeek(widget.id, week)),
          onDeleteWeek: (week) => _deleteWeek(plan, week),
          startDate: plan.startDate,
          readOnly: isClientPlanReadOnly(plan),
        );
        final header = _header(l, plan);
        final footer = actions.readOnly
            ? const SizedBox.shrink()
            : Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('plan-add-week'),
                  onPressed: !_busy && plan.weeks < maxWeeks
                      ? () => _run((repo) => repo.addWeek(widget.id))
                      : null,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l.planAddWeek),
                ),
              );
        return wide
            ? PlanGrid(
                plan: plan,
                actions: actions,
                header: header,
                footer: footer,
                padding: padding,
              )
            : PlanWeekList(
                plan: plan,
                actions: actions,
                header: header,
                footer: footer,
                padding: padding,
              );
      },
    );
  }

  Widget _topBar(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WorkoutsTabs(location: Routes.coachPlan(widget.id)),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => context.go(Routes.coachPlans),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: Text(l.planBackToList),
        ),
      ),
      const SizedBox(height: 8),
    ],
  );

  Widget _header(AppLocalizations l, WorkoutPlan plan) {
    final theme = Theme.of(context);
    final description = plan.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topBar(l),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (plan.clientId != null) ...[
                    const SizedBox(height: 4),
                    ClientPlanHeader(
                      plan: plan,
                      today: dateOnly(ref.read(nowProvider)()),
                    ),
                  ],
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(color: AppTokens.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            if (plan.clientId == null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  key: const Key('plan-assign'),
                  onPressed: _busy ? null : () => _assign(plan),
                  child: Text(l.planAssign),
                ),
              ),
            if (!isClientPlanReadOnly(plan))
              IconButton(
                key: const Key('plan-edit-details'),
                tooltip: l.planEditDetails,
                onPressed: _busy ? null : () => _editDetails(plan),
                icon: const Icon(Icons.edit_outlined),
              ),
            if (plan.clientId != null)
              ?clientPlanMenu(
                context,
                plan,
                enabled: !_busy,
                onChangeStart: () => _changeStart(plan),
                onEnd: _end,
                onDelete: () => _deleteClientPlan(plan),
              ),
          ],
        ),
        if (plan.workouts.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l.planEmptyHint,
            style: const TextStyle(color: AppTokens.textSubtle),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _failure(AppLocalizations l, Object? error) {
    final e = error is ApiError ? error : const ApiError(code: 'UNKNOWN');
    final gone = e.code == 'WORKOUT_PLAN_NOT_FOUND';
    return ListMessage(
      icon: gone ? Icons.search_off : Icons.cloud_off_outlined,
      title: errorMessage(l, e),
      action: gone
          ? OutlinedButton(
              onPressed: () => context.go(_listRoute()),
              child: Text(l.planBackToList),
            )
          : OutlinedButton(
              onPressed: () => ref.invalidate(planProvider(widget.id)),
              child: Text(l.retry),
            ),
    );
  }
}
