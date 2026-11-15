import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/list_page_parts.dart';
import 'food_list_query.dart';
import 'food_scope_filter.dart';
import 'food_tile.dart';
import 'foods_repository.dart';

/// Opens the food picker: a full-height sheet on phones, a dialog-sized one
/// on wide screens. Returns the tapped food, or null when dismissed.
Future<Food?> showFoodPickerSheet(BuildContext context) {
  final wide = MediaQuery.sizeOf(context).width >= listNarrowBreakpoint;
  return showModalBottomSheet<Food>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: wide ? const BoxConstraints(maxWidth: 640) : null,
    builder: (_) => FractionallySizedBox(
      heightFactor: wide ? 0.8 : 1,
      child: const _FoodPicker(),
    ),
  );
}

class _FoodPicker extends ConsumerStatefulWidget {
  const _FoodPicker();

  @override
  ConsumerState<_FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<_FoodPicker> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;
  var _query = const FoodListQuery();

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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(foodListProvider(_query));
    final page = result.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.foodPickerTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l.cancel,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ListSearchField(
            controller: _search,
            onChanged: _onSearchChanged,
            hint: l.foodSearch,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: FoodScopeFilter(
            value: _query.scope,
            options: const [
              FoodListScope.all,
              FoodListScope.mine,
              FoodListScope.valueLibrary,
            ],
            onChanged: (s) => setState(() => _query = _query.withScope(s)),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              if (result.hasError && !result.isLoading)
                ListMessage(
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
              else if (page == null)
                const ListCentered(child: CircularProgressIndicator())
              else if (page.items.isEmpty)
                ListMessage(
                  icon: _query.hasSearch
                      ? Icons.search_off
                      : Icons.restaurant_menu,
                  title: _query.hasSearch ? l.foodsNoMatch : l.foodsEmpty,
                )
              else ...[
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
                        onTap: () => Navigator.of(context).pop(food),
                      ),
                    ),
                  ),
                ListPagination(
                  page: page.page,
                  size: page.size,
                  itemCount: page.items.length,
                  totalItems: page.totalItems,
                  totalPages: page.totalPages,
                  onPage: (p) => setState(() => _query = _query.withPage(p)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
