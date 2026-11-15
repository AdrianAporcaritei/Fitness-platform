import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../foods/nutrition_format.dart';
import '../foods/picker_sheet_scaffold.dart';
import 'recipe_list_query.dart';
import 'recipes_repository.dart';

/// Opens the recipe picker. Returns the tapped recipe, or null when
/// dismissed.
Future<RecipeSummary?> showRecipePickerSheet(BuildContext context) =>
    showPickerSheet<RecipeSummary>(context, const _RecipePicker());

class _RecipePicker extends ConsumerStatefulWidget {
  const _RecipePicker();

  @override
  ConsumerState<_RecipePicker> createState() => _RecipePickerState();
}

class _RecipePickerState extends ConsumerState<_RecipePicker> {
  var _query = const RecipeListQuery();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final result = ref.watch(recipeListProvider(_query));
    final page = result.value;
    const muted = TextStyle(color: AppTokens.textMuted);
    return PickerSheetScaffold(
      title: l.recipePickerTitle,
      searchHint: l.recipeSearch,
      onSearch: (v) => setState(() => _query = _query.withSearch(v)),
      children: [
        if (result.hasError && !result.isLoading)
          ListMessage(
            icon: Icons.cloud_off_outlined,
            title: l.recipesLoadError,
            body: errorMessage(l, switch (result.error) {
              final ApiError e => e,
              _ => const ApiError(code: 'UNKNOWN'),
            }),
            action: OutlinedButton(
              onPressed: () => ref.invalidate(recipeListProvider),
              child: Text(l.retry),
            ),
          )
        else if (page == null)
          const ListCentered(child: CircularProgressIndicator())
        else if (page.items.isEmpty)
          ListMessage(
            icon: _query.hasSearch
                ? Icons.search_off
                : Icons.menu_book_outlined,
            title: _query.hasSearch ? l.recipesNoMatch : l.recipesEmpty,
          )
        else ...[
          for (final recipe in page.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppTokens.surface,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: AppTokens.border),
                  borderRadius: BorderRadius.circular(AppTokens.radius),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => Navigator.of(context).pop(recipe),
                  title: Text(recipe.title, overflow: TextOverflow.ellipsis),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.recipeServingsCount(recipe.servings),
                        style: muted,
                      ),
                      Text(
                        l.recipeKcalPerServing(n.format(recipe.kcal)),
                        style: muted,
                      ),
                    ],
                  ),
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
