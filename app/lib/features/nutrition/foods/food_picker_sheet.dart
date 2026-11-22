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
import 'picker_sheet_scaffold.dart';

/// Opens the food picker: a full-height sheet on phones, a dialog-sized one
/// on wide screens. Returns the tapped food, or null when dismissed.
/// [clientId] makes a coach also see that client's foods.
Future<Food?> showFoodPickerSheet(BuildContext context, {String? clientId}) =>
    showPickerSheet<Food>(
      context,
      Column(
        children: [
          PickerSheetHeader(
            title: AppLocalizations.of(context).foodPickerTitle,
          ),
          Expanded(
            child: FoodPickerList(
              clientId: clientId,
              onPick: (food) => Navigator.of(context).pop(food),
            ),
          ),
        ],
      ),
    );

/// The searchable, filterable food list of the picker. [onPick] gets the
/// tapped food; [action] sits above the list.
class FoodPickerList extends ConsumerStatefulWidget {
  const FoodPickerList({
    super.key,
    this.clientId,
    required this.onPick,
    this.action,
  });

  final String? clientId;
  final ValueChanged<Food> onPick;
  final Widget? action;

  @override
  ConsumerState<FoodPickerList> createState() => _FoodPickerListState();
}

class _FoodPickerListState extends ConsumerState<FoodPickerList> {
  late var _query = FoodListQuery(clientId: widget.clientId);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(foodListProvider(_query));
    final page = result.value;
    return PickerSheetScaffold(
      searchHint: l.foodSearch,
      onSearch: (v) => setState(() => _query = _query.withSearch(v)),
      filter: FoodScopeFilter(
        value: _query.scope,
        options: const [
          FoodListScope.all,
          FoodListScope.mine,
          FoodListScope.valueLibrary,
        ],
        onChanged: (s) => setState(() => _query = _query.withScope(s)),
      ),
      children: [
        if (widget.action != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: widget.action,
          ),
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
            icon: _query.hasSearch ? Icons.search_off : Icons.restaurant_menu,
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
                  onTap: () => widget.onPick(food),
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
    );
  }
}
