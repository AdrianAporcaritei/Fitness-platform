import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../foods/food_form_dialog.dart';
import '../foods/food_list_query.dart';
import '../foods/food_scope_filter.dart';
import '../foods/food_tile.dart';
import '../foods/foods_repository.dart';
import 'nutrition_tabs.dart';

/// Below this width the page uses phone gutters.
const _narrowBreakpoint = 600.0;

/// The coach's own foods: search and server-side paging kept in the URL
/// ([query]), create / edit in a dialog, delete after a confirmation.
class CoachFoodsPage extends ConsumerStatefulWidget {
  const CoachFoodsPage({super.key, required this.query});

  final FoodListQuery query;

  @override
  ConsumerState<CoachFoodsPage> createState() => _CoachFoodsPageState();
}

class _CoachFoodsPageState extends ConsumerState<CoachFoodsPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  late final _search = TextEditingController(text: widget.query.search);
  Timer? _debounce;

  @override
  void didUpdateWidget(CoachFoodsPage old) {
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

  void _show(FoodListQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: Routes.coachFoods,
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

  void _reload() => ref.invalidate(foodListProvider);

  /// An empty page after the last one.
  bool _isPastEnd(FoodPage page) =>
      page.items.isEmpty &&
      widget.query.page > 0 &&
      widget.query.page >= page.totalPages;

  // The dialog invalidates the list itself after a save.
  Future<void> _edit(Food? food) => showFoodFormDialog(context, initial: food);

  Future<void> _copy(Food food) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(foodsRepositoryProvider).copy(food.id);
      if (!mounted) return;
      ref.invalidate(foodListProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.foodCopied)));
    } catch (e) {
      if (!mounted) return;
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      if (error.code == 'FOOD_NOT_FOUND') ref.invalidate(foodListProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage(l, error))));
    }
  }

  Future<void> _delete(Food food) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.foodDelete,
      body: l.foodDeleteConfirm(food.name),
      confirmLabel: l.foodDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(foodsRepositoryProvider).delete(food.id);
      if (!mounted) return;
      ref.invalidate(foodListProvider);
    } catch (e) {
      if (!mounted) return;
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage(l, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final result = ref.watch(foodListProvider(query));

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(query.withPage(max(0, page.totalPages - 1)));
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < _narrowBreakpoint ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const NutritionTabs(location: Routes.coachFoods),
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
                            decoration: InputDecoration(
                              hintText: l.foodSearch,
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: () => _edit(null),
                          child: Text(l.foodNew),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FoodScopeFilter(
                      value: query.scope,
                      options: const [
                        FoodListScope.all,
                        FoodListScope.mine,
                        FoodListScope.valueLibrary,
                      ],
                      onChanged: (s) => _show(query.withScope(s)),
                    ),
                    const SizedBox(height: 16),
                    if (result.hasError && !result.isLoading)
                      ListMessage(
                        icon: Icons.cloud_off_outlined,
                        title: l.foodsLoadError,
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
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPage(BuildContext context, FoodPage page) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    if (page.items.isEmpty) {
      if (_isPastEnd(page)) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return ListMessage(
        icon: query.hasSearch ? Icons.search_off : Icons.restaurant_menu,
        title: query.hasSearch ? l.foodsNoMatch : l.foodsEmpty,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final food in page.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: AppTokens.surface,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: AppTokens.border),
                borderRadius: BorderRadius.circular(AppTokens.radius),
              ),
              clipBehavior: Clip.antiAlias,
              child: FoodTile(
                food: food,
                showOwner: true,
                onTap: food.owner == FoodOwner.valueLibrary
                    ? null
                    : () => _edit(food),
                trailing: PopupMenuButton<void>(
                  icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
                  itemBuilder: (_) => [
                    if (food.owner == FoodOwner.valueLibrary)
                      PopupMenuItem(
                        onTap: () => _copy(food),
                        child: Text(l.foodCopyToMine),
                      )
                    else
                      PopupMenuItem(
                        onTap: () => _delete(food),
                        child: Text(
                          l.foodDelete,
                          style: const TextStyle(color: AppTokens.errorText),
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
