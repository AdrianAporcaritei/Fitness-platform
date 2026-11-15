import 'dart:async';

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
import '../foods/food_form_dialog.dart';
import '../foods/food_list_query.dart';
import '../foods/food_scope_filter.dart';
import '../foods/food_tile.dart';
import '../foods/foods_repository.dart';

/// The client's own foods: debounced search and paging in local state,
/// create / edit in a dialog, delete after a confirmation.
class MyFoodsPage extends ConsumerStatefulWidget {
  const MyFoodsPage({super.key});

  @override
  ConsumerState<MyFoodsPage> createState() => _MyFoodsPageState();
}

class _MyFoodsPageState extends ConsumerState<MyFoodsPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;
  var _query = const FoodListQuery(scope: FoodListScope.mine);

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) setState(() => _query = _query.withSearch(value));
    });
  }

  void _setPage(int page) => setState(() => _query = _query.withPage(page));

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
    final repository = ref.read(foodsRepositoryProvider);
    try {
      await repository.delete(food.id);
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
    final result = ref.watch(foodListProvider(_query));
    final page = result.value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l.mealsBackToMeals,
                      onPressed: () => context.go(Routes.meals),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: Text(
                        l.myFoodsTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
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
                      onPressed: () => showFoodFormDialog(context),
                      child: Text(l.foodNew),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FoodScopeFilter(
                  value: _query.scope,
                  options: const [
                    FoodListScope.mine,
                    FoodListScope.valueLibrary,
                  ],
                  onChanged: (s) =>
                      setState(() => _query = _query.withScope(s)),
                ),
                const SizedBox(height: 16),
                if (result.hasError && !result.isLoading)
                  _Message(
                    icon: Icons.cloud_off_outlined,
                    title: l.foodsLoadError,
                    body: errorMessage(l, switch (result.error) {
                      final ApiError e => e,
                      _ => const ApiError(code: 'UNKNOWN'),
                    }),
                    action: OutlinedButton(
                      onPressed: () => ref.invalidate(foodListProvider),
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
  }

  Widget _buildPage(BuildContext context, FoodPage page) {
    final l = AppLocalizations.of(context);
    if (page.items.isEmpty) {
      // Past the last page (a delete emptied it): step back.
      if (_query.page > 0 && _query.page >= page.totalPages) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _setPage(page.totalPages > 0 ? page.totalPages - 1 : 0);
          }
        });
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return _Message(
        icon: _query.hasSearch ? Icons.search_off : Icons.restaurant_menu,
        title: _query.hasSearch ? l.foodsNoMatch : l.foodsEmpty,
      );
    }
    final first = page.page * page.size + 1;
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
                    : () => showFoodFormDialog(context, initial: food),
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
              onPressed: page.page > 0 ? () => _setPage(page.page - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l.nextPage,
              onPressed: page.page + 1 < page.totalPages
                  ? () => _setPage(page.page + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final body = this.body;
    final action = this.action;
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
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 20), action],
        ],
      ),
    );
  }
}
