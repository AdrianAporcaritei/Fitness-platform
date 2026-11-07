import 'dart:async';
import 'dart:math';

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
import '../workouts_tabs.dart';
import 'plan_details_dialog.dart';
import 'plan_list_query.dart';
import 'plans_repository.dart';

/// Below this width the page uses phone gutters and rows stack.
const _narrowBreakpoint = 600.0;

/// The coach's workout library: search and server-side paging, both kept in
/// the URL ([query]).
class PlansPage extends ConsumerStatefulWidget {
  const PlansPage({super.key, required this.query});

  final PlanListQuery query;

  @override
  ConsumerState<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends ConsumerState<PlansPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  late final _search = TextEditingController(text: widget.query.search);
  Timer? _debounce;
  bool _busy = false;

  @override
  void didUpdateWidget(PlansPage old) {
    super.didUpdateWidget(old);
    // The URL changed from outside the field (clear search, back button).
    if (widget.query.search != _search.text && _debounce?.isActive != true) {
      _search.text = widget.query.search;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _show(PlanListQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: Routes.coachPlans,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) _show(widget.query.withSearch(value));
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    _show(const PlanListQuery());
  }

  Future<void> _create() async {
    final plan = await showPlanDetailsDialog(context);
    if (plan != null && mounted) {
      _reload();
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
      if (mounted) _snack(errorMessage(l, e));
      _reload();
      return;
    }
    if (!mounted) return;
    final saved = await showPlanDetailsDialog(context, plan: plan);
    if (saved != null) _reload();
  }

  void _reload() => ref.invalidate(planListProvider);

  /// An empty page after the last one.
  bool _isPastEnd(WorkoutPlanPage page) =>
      page.items.isEmpty &&
      widget.query.page > 0 &&
      widget.query.page >= page.totalPages;

  Future<void> _duplicate(WorkoutPlanSummary item) {
    final l = AppLocalizations.of(context);
    return _runAction(() async {
      await ref.read(plansRepositoryProvider).duplicate(item.id);
      _snack(l.planDuplicated);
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
    await _runAction(() async {
      await ref.read(plansRepositoryProvider).delete(item.id);
      _snack(l.planDeleted);
    });
  }

  /// Runs a row action, reports a failure, then reloads the list (also after
  /// a failure: the workout may have changed meanwhile).
  Future<void> _runAction(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on ApiError catch (e) {
      if (mounted) _snack(errorMessage(AppLocalizations.of(context), e));
    } catch (_) {
      if (mounted) {
        _snack(
          errorMessage(
            AppLocalizations.of(context),
            const ApiError(code: 'UNKNOWN'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _reload();
      }
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final result = ref.watch(planListProvider(query));

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(query.withPage(max(0, page.totalPages - 1)));
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrowBreakpoint;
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
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: TextField(
                  controller: _search,
                  onChanged: _onSearchChanged,
                  maxLength: 100,
                  decoration: InputDecoration(
                    hintText: l.plansSearchHint,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    counterText: '',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (result.hasError && !result.isLoading)
              _Message(
                icon: Icons.cloud_off_outlined,
                title: errorMessage(l, switch (result.error) {
                  final ApiError e => e,
                  _ => const ApiError(code: 'UNKNOWN'),
                }),
                action: OutlinedButton(
                  onPressed: _reload,
                  child: Text(l.retry),
                ),
              )
            else if (page != null)
              // After invalidate or Retry the previous rows stay visible while
              // reloading; a new search or page shows the spinner instead.
              _buildPage(context, page, narrow: narrow)
            else
              const _Centered(child: CircularProgressIndicator()),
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
        return const _Centered(child: CircularProgressIndicator());
      }
      return query.hasFilters
          ? _Message(
              icon: Icons.search_off,
              title: l.plansNoMatches,
              action: OutlinedButton(
                onPressed: _clearSearch,
                child: Text(l.workoutsClearSearch),
              ),
            )
          : _Message(
              icon: Icons.fitness_center,
              title: l.plansEmpty,
              action: FilledButton(onPressed: _create, child: Text(l.plansNew)),
            );
    }
    final first = page.page * page.size + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in page.items)
          _PlanRow(
            item,
            narrow: narrow,
            enabled: !_busy,
            onEdit: () => _edit(item),
            onDuplicate: () => _duplicate(item),
            onDelete: () => _delete(item),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              l.clientsRange(
                first,
                first + page.items.length - 1,
                page.totalItems,
              ),
              style: const TextStyle(color: AppTokens.textSubtle),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l.previousPage,
              onPressed: page.page > 0
                  ? () => _show(query.withPage(page.page - 1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l.nextPage,
              onPressed: page.page + 1 < page.totalPages
                  ? () => _show(query.withPage(page.page + 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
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

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.action,
  });

  final IconData icon;
  final String title;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTokens.textSubtle),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          action,
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Center(child: child),
  );
}
