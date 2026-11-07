import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../list_page_parts.dart';
import '../workouts_tabs.dart';
import 'plan_details_dialog.dart';
import 'plan_list_query.dart';
import 'plans_repository.dart';

/// The coach's workout plans: search and server-side paging, both kept in the
/// URL ([query]).
class PlansPage extends ConsumerStatefulWidget {
  const PlansPage({super.key, required this.query});

  final PlanListQuery query;

  @override
  ConsumerState<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends ConsumerState<PlansPage>
    with ListPageLogic<PlansPage> {
  @override
  String get querySearch => widget.query.search;

  @override
  void showSearch(String search) => _show(widget.query.withSearch(search));

  @override
  void showPage(int page) => _show(widget.query.withPage(page));

  @override
  void reloadList() => ref.invalidate(planListProvider);

  void _show(PlanListQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: Routes.coachPlans,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  Future<void> _create() async {
    final plan = await showPlanDetailsDialog(context);
    if (plan != null && mounted) {
      reloadList();
      context.go(Routes.coachPlan(plan.id));
    }
  }

  /// Loads the full plan (the list rows are summaries), then edits it.
  Future<void> _edit(WorkoutPlanSummary item) async {
    final l = AppLocalizations.of(context);
    WorkoutPlan plan;
    try {
      plan = await ref.read(plansRepositoryProvider).get(item.id);
    } on ApiError catch (e) {
      if (mounted) snack(errorMessage(l, e));
      reloadList();
      return;
    }
    if (!mounted) return;
    final saved = await showPlanDetailsDialog(context, plan: plan);
    if (saved != null) reloadList();
  }

  Future<void> _duplicate(WorkoutPlanSummary item) {
    final l = AppLocalizations.of(context);
    return runAction(() async {
      await ref.read(plansRepositoryProvider).duplicate(item.id);
      snack(l.planDuplicated);
    });
  }

  Future<void> _delete(WorkoutPlanSummary item) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.planDeleteTitle,
      body: l.planDeleteBody(item.name),
      confirmLabel: l.workoutDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await runAction(() async {
      await ref.read(plansRepositoryProvider).delete(item.id);
      snack(l.planDeleted);
    });
  }

  bool _isPastEnd(WorkoutPlanPage page) => isPastEnd(
    itemCount: page.items.length,
    page: widget.query.page,
    totalPages: page.totalPages,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final result = ref.watch(planListProvider(query));

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      showLastPageAfterFrame(page.totalPages);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < listNarrowBreakpoint;
        final gutter = narrow ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            WorkoutsTabs(location: Routes.coachPlans),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(onPressed: _create, child: Text(l.plansNew)),
            ),
            const SizedBox(height: 16),
            ListSearchField(
              controller: search,
              onChanged: onSearchChanged,
              hint: l.plansSearchHint,
            ),
            const SizedBox(height: 16),
            if (result.hasError && !result.isLoading)
              ListMessage(
                icon: Icons.cloud_off_outlined,
                title: errorMessage(l, switch (result.error) {
                  final ApiError e => e,
                  _ => const ApiError(code: 'UNKNOWN'),
                }),
                action: OutlinedButton(
                  onPressed: reloadList,
                  child: Text(l.retry),
                ),
              )
            else if (page != null)
              // After invalidate or Retry the previous rows stay visible while
              // reloading; a new search or page shows the spinner instead.
              _buildPage(context, page, narrow: narrow)
            else
              const ListCentered(child: CircularProgressIndicator()),
          ],
        );
      },
    );
  }

  Widget _buildPage(
    BuildContext context,
    WorkoutPlanPage page, {
    required bool narrow,
  }) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    if (page.items.isEmpty) {
      if (_isPastEnd(page)) {
        return const ListCentered(child: CircularProgressIndicator());
      }
      return query.hasFilters
          ? ListMessage(
              icon: Icons.search_off,
              title: l.plansNoMatches,
              action: OutlinedButton(
                onPressed: clearSearch,
                child: Text(l.workoutsClearSearch),
              ),
            )
          : ListMessage(
              icon: Icons.fitness_center,
              title: l.plansEmpty,
              action: FilledButton(onPressed: _create, child: Text(l.plansNew)),
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in page.items)
          _PlanRow(
            item,
            narrow: narrow,
            enabled: !busy,
            onEdit: () => _edit(item),
            onDuplicate: () => _duplicate(item),
            onDelete: () => _delete(item),
          ),
        const SizedBox(height: 4),
        ListPagination(
          page: page.page,
          size: page.size,
          itemCount: page.items.length,
          totalItems: page.totalItems,
          totalPages: page.totalPages,
          onPage: showPage,
        ),
      ],
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(
    this.item, {
    required this.narrow,
    required this.enabled,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  final WorkoutPlanSummary item;
  final bool narrow;
  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final count = Text(
      l.planSummary(item.weeks, item.workoutCount),
      style: const TextStyle(color: AppTokens.textMuted),
    );
    final updated = Text(
      l.workoutUpdated(
        DateFormat.yMMMd(locale).format(item.updatedAt.toLocal()),
      ),
      style: const TextStyle(fontSize: 12, color: AppTokens.textSubtle),
    );
    final name = Text(
      item.name,
      style: const TextStyle(fontWeight: FontWeight.w500),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTokens.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppTokens.border),
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radius),
          onTap: () => context.go(Routes.coachPlan(item.id)),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: narrow
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              name,
                              const SizedBox(height: 4),
                              count,
                              const SizedBox(height: 2),
                              updated,
                            ],
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(flex: 3, child: name),
                            Expanded(flex: 2, child: count),
                            Expanded(flex: 2, child: updated),
                          ],
                        ),
                ),
                PopupMenuButton<void>(
                  enabled: enabled,
                  icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      onTap: onEdit,
                      child: Text(l.planEditDetails),
                    ),
                    PopupMenuItem(
                      onTap: onDuplicate,
                      child: Text(l.workoutDuplicate),
                    ),
                    PopupMenuItem(
                      onTap: onDelete,
                      child: Text(
                        l.workoutDelete,
                        style: const TextStyle(color: AppTokens.errorText),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
