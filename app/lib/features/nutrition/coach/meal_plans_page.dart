import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../meal_plans/meal_plan_labels.dart';
import '../meal_plans/meal_plan_list_query.dart';
import '../meal_plans/meal_plans_repository.dart';
import 'new_meal_plan_dialog.dart';
import 'nutrition_tabs.dart';

/// The coach's meal-plan templates: search and server-side paging kept in the
/// URL ([query]), create in a dialog, duplicate, delete after a confirmation.
class MealPlansPage extends ConsumerStatefulWidget {
  const MealPlansPage({super.key, required this.query});

  final MealPlanListQuery query;

  @override
  ConsumerState<MealPlansPage> createState() => _MealPlansPageState();
}

class _MealPlansPageState extends ConsumerState<MealPlansPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  late final _search = TextEditingController(text: widget.query.search);
  Timer? _debounce;

  @override
  void didUpdateWidget(MealPlansPage old) {
    super.didUpdateWidget(old);
    // The URL changed from outside the field (back button).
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

  void _show(MealPlanListQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: Routes.coachMealPlans,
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

  void _reload() => ref.invalidate(mealPlanListProvider);

  /// An empty page after the last one.
  bool _isPastEnd(MealPlanPage page) =>
      page.items.isEmpty &&
      widget.query.page > 0 &&
      widget.query.page >= page.totalPages;

  void _snack(String message, {SnackKind kind = SnackKind.error}) =>
      showAppSnack(context, message, kind: kind);

  void _fail(Object e) {
    final l = AppLocalizations.of(context);
    final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
    _snack(errorMessage(l, error));
  }

  Future<void> _create() async {
    final plan = await showNewMealPlanDialog(context);
    if (plan == null || !mounted) return;
    context.go(Routes.coachMealPlan(plan.id));
  }

  Future<void> _duplicate(MealPlanSummary plan) async {
    final l = AppLocalizations.of(context);
    try {
      await ref.read(mealPlansRepositoryProvider).duplicate(plan.id);
      if (!mounted) return;
      ref.invalidate(mealPlanListProvider);
      _snack(l.mealPlanDuplicated, kind: SnackKind.success);
    } catch (e) {
      if (mounted) _fail(e);
    }
  }

  Future<void> _delete(MealPlanSummary plan) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.mealPlanDelete,
      body: l.mealPlanDeleteConfirm(plan.name),
      confirmLabel: l.mealPlanDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(mealPlansRepositoryProvider).delete(plan.id);
      if (!mounted) return;
      ref.invalidate(mealPlanListProvider);
    } catch (e) {
      if (!mounted) return;
      // The plan may be gone already (another tab): drop the stale row.
      ref.invalidate(mealPlanListProvider);
      _fail(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final result = ref.watch(mealPlanListProvider(query));

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(query.withPage(max(0, page.totalPages - 1)));
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < listNarrowBreakpoint
            ? 16.0
            : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const NutritionTabs(location: Routes.coachMealPlans),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _search,
                            onChanged: _onSearchChanged,
                            maxLength: 100,
                            decoration: InputDecoration(
                              hintText: l.mealPlanSearch,
                              prefixIcon: const Icon(Icons.search),
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _create,
                          child: Text(l.mealPlanNew),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (result.hasError && !result.isLoading)
                      ListMessage(
                        icon: Icons.cloud_off_outlined,
                        title: l.mealPlansLoadError,
                        body: errorMessage(l, switch (result.error) {
                          final ApiError e => e,
                          _ => const ApiError(code: 'UNKNOWN'),
                        }),
                        action: OutlinedButton(
                          onPressed: _reload,
                          child: Text(l.retry),
                        ),
                      )
                    else if (page != null)
                      _buildPage(context, page)
                    else
                      const ListCentered(child: CircularProgressIndicator()),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPage(BuildContext context, MealPlanPage page) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    if (page.items.isEmpty) {
      if (_isPastEnd(page)) {
        return const ListCentered(child: CircularProgressIndicator());
      }
      return ListMessage(
        icon: query.hasSearch
            ? Icons.search_off
            : Icons.restaurant_menu_outlined,
        title: query.hasSearch ? l.mealPlansNoMatch : l.mealPlansEmpty,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final plan in page.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: AppTokens.surface,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: AppTokens.border),
                borderRadius: BorderRadius.circular(AppTokens.radius),
              ),
              clipBehavior: Clip.antiAlias,
              child: _MealPlanTile(
                plan: plan,
                onTap: () => context.go(Routes.coachMealPlan(plan.id)),
                trailing: PopupMenuButton<void>(
                  icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      onTap: () => _duplicate(plan),
                      child: Text(l.mealPlanDuplicate),
                    ),
                    PopupMenuItem(
                      onTap: () => _delete(plan),
                      child: Text(
                        l.mealPlanDelete,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppTokens.errorText),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        ListPagination(
          page: page.page,
          size: page.size,
          itemCount: page.items.length,
          totalItems: page.totalItems,
          totalPages: page.totalPages,
          onPage: (p) => _show(query.withPage(p)),
        ),
      ],
    );
  }
}

/// One meal plan in the list: name, first line of the description, days.
class _MealPlanTile extends StatelessWidget {
  const _MealPlanTile({required this.plan, this.onTap, this.trailing});

  final MealPlanSummary plan;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodyMedium!.muted;
    final description = plan.description?.trim().split('\n').first ?? '';
    return ListTile(
      onTap: onTap,
      title: Text(plan.name, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description.isNotEmpty)
            Text(
              description,
              style: muted,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Text(mealPlanDaysLabel(l, plan.cycleDays), style: muted),
        ],
      ),
      trailing: trailing,
    );
  }
}
