import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../diary/diary_repository.dart';
import '../meal_plans/meal_plan_labels.dart';
import 'add_to_meal_sheet.dart';
import 'amount_dialog.dart';
import 'client_meal_card.dart';
import 'client_meal_plans_repository.dart';
import 'meal_details_dialog.dart';
import 'meal_item_sheet.dart';

/// How a planned meal shows whether it was eaten.
enum EatenTick { none, checkbox, readOnly }

/// A planned meal of a client's day with its plan editing: on an [editable]
/// day items open the item sheet and can be added; the coach also gets a
/// menu to edit or delete the meal. Every write refreshes the meal day and
/// the diary.
class PlannedMealCard extends StatelessWidget {
  const PlannedMealCard({
    super.key,
    required this.clientId,
    required this.date,
    required this.asCoach,
    required this.meal,
    required this.editable,
    this.eatenTick = EatenTick.none,
    this.onEaten,
  });

  final String clientId;
  final DateTime date;
  final bool asCoach;
  final Meal meal;
  final bool editable;

  /// How the meal's eaten state shows; [onEaten] is the tick's change
  /// handler, null when ticking is not possible right now.
  final EatenTick eatenTick;
  final ValueChanged<bool>? onEaten;

  @override
  Widget build(BuildContext context) {
    return ClientMealCard(
      eaten: _eaten(context),
      meal: meal,
      asCoach: asCoach,
      onItemTap: editable
          ? (item) => showMealItemSheet(
              context,
              clientId: clientId,
              date: date,
              itemId: item.id,
              asCoach: asCoach,
            )
          : null,
      onAdd: editable ? () => _addItem(context) : null,
      menu: asCoach && editable
          ? _MealMenu(
              onEdit: () => _editMeal(context),
              onDelete: () => _deleteMeal(context),
            )
          : null,
    );
  }

  Widget? _eaten(BuildContext context) {
    final ticked = meal.eatenAt != null;
    switch (eatenTick) {
      case EatenTick.none:
        return null;
      case EatenTick.checkbox:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              key: Key('diary-eaten-${meal.id}'),
              value: ticked,
              onChanged: onEaten == null ? null : (v) => onEaten!(v ?? false),
            ),
            Text(AppLocalizations.of(context).diaryEaten),
          ],
        );
      case EatenTick.readOnly:
        if (!ticked) return null;
        return Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            key: Key('diary-eaten-check-${meal.id}'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check, size: 18, color: AppTokens.success),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(context).diaryEaten,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppTokens.success),
              ),
            ],
          ),
        );
    }
  }

  /// Picks a food or recipe, asks for its amount and adds it to the meal.
  Future<void> _addItem(BuildContext context) async {
    final write = _MealDayWrite.of(context, clientId, date);
    final choice = await showAddToMealSheet(
      context,
      clientId: asCoach ? clientId : null,
    );
    if (choice == null || !context.mounted) return;
    final MealItemRequest request;
    switch (choice) {
      case AddFood(:final food):
        final amount = await showFoodAmountDialog(
          context,
          foodName: food.name,
          portionName: food.portionName,
          portionG: food.portionG?.toDouble(),
        );
        if (amount == null) return;
        request = MealItemRequest(
          kind: MealItemKind.food,
          foodId: food.id,
          quantityG: amount.quantityG,
          portionCount: amount.portionCount,
        );
      case AddRecipe(:final recipe):
        final servings = await showServingsDialog(context);
        if (servings == null) return;
        request = MealItemRequest(
          kind: MealItemKind.recipe,
          recipeId: recipe.id,
          servings: servings,
        );
    }
    await write.run((repo) => repo.addItem(clientId, meal.id, request));
  }

  Future<void> _editMeal(BuildContext context) async {
    final write = _MealDayWrite.of(context, clientId, date);
    final request = await showMealDetailsDialog(context, initial: meal);
    if (request == null) return;
    await write.run((repo) => repo.updateMeal(clientId, meal.id, request));
  }

  Future<void> _deleteMeal(BuildContext context) async {
    final write = _MealDayWrite.of(context, clientId, date);
    final l = AppLocalizations.of(context);
    final name = meal.name?.trim() ?? '';
    final confirmed = await showConfirmDialog(
      context,
      title: l.mealDeleteTitle,
      body: l.mealDeleteBody(
        name.isEmpty ? mealTypeLabel(l, meal.mealType) : name,
      ),
      confirmLabel: l.mealSheetDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    await write.run((repo) => repo.deleteMeal(clientId, meal.id));
  }
}

/// The coach's button that adds a meal to a client's (editable) plan day.
class AddMealButton extends StatelessWidget {
  const AddMealButton({super.key, required this.clientId, required this.date});

  final String clientId;
  final DateTime date;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton.icon(
      key: const Key('meal-add'),
      onPressed: () => _addMeal(context),
      icon: const Icon(Icons.add),
      label: Text(AppLocalizations.of(context).mealAdd),
    ),
  );

  Future<void> _addMeal(BuildContext context) async {
    final write = _MealDayWrite.of(context, clientId, date);
    final request = await showMealDetailsDialog(context);
    if (request == null) return;
    await write.run((repo) => repo.addMeal(clientId, date, request));
  }
}

/// "This day can't be changed.": the plan day is past its edit window.
class MealDayLockNote extends StatelessWidget {
  const MealDayLockNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, size: 16, color: AppTokens.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            AppLocalizations.of(context).mealDayLocked,
            style: Theme.of(context).textTheme.bodyMedium?.muted,
          ),
        ),
      ],
    ),
  );
}

/// Invalidates everything that shows a client's plan day on [date]: the
/// meal day, its week totals and the diary (day and eaten ranges).
void refreshMealDay(
  ProviderContainer container, {
  required String clientId,
  required DateTime date,
}) {
  final key = (clientId: clientId, date: date);
  container
    ..invalidate(mealDayRangeProvider)
    ..invalidate(clientMealDayProvider(key))
    ..invalidate(diaryDayProvider(key))
    ..invalidate(diaryRangeProvider);
}

/// A plan write on one day. Everything it needs after the await is captured
/// up front (from a mounted context), so a disposed widget does no harm.
class _MealDayWrite {
  _MealDayWrite._(
    this._container,
    this._messenger,
    this._l,
    this._clientId,
    this._date,
  );

  factory _MealDayWrite.of(
    BuildContext context,
    String clientId,
    DateTime date,
  ) => _MealDayWrite._(
    ProviderScope.containerOf(context),
    ScaffoldMessenger.of(context),
    AppLocalizations.of(context),
    clientId,
    date,
  );

  final ProviderContainer _container;
  final ScaffoldMessengerState _messenger;
  final AppLocalizations _l;
  final String _clientId;
  final DateTime _date;

  /// Runs [action], then refreshes the day.
  Future<void> run(
    Future<Object?> Function(ClientMealPlansRepository repo) action,
  ) async {
    void refresh() =>
        refreshMealDay(_container, clientId: _clientId, date: _date);
    try {
      await action(_container.read(clientMealPlansRepositoryProvider));
    } catch (e) {
      // Field errors (items TOO_MANY, name TOO_LONG...) carry the useful
      // message; the day may have changed under us.
      showAppSnackOn(
        _messenger,
        detailedErrorMessage(_l, e),
        kind: SnackKind.error,
      );
      if (e is ApiError &&
          const {
            'DAY_LOCKED',
            'MEAL_NOT_FOUND',
            'MEAL_DAY_NOT_FOUND',
          }.contains(e.code)) {
        refresh();
      }
      return;
    }
    refresh();
  }
}

class _MealMenu extends StatelessWidget {
  const _MealMenu({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<VoidCallback>(
      tooltip: l.openMenu,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(value: onEdit, child: Text(l.edit)),
        PopupMenuItem(value: onDelete, child: Text(l.mealSheetDelete)),
      ],
    );
  }
}
