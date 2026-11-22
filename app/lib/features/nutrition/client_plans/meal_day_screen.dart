import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../meal_plans/meal_plan_labels.dart';
import 'add_to_meal_sheet.dart';
import 'amount_dialog.dart';
import 'client_meal_card.dart';
import 'client_meal_plans_repository.dart';
import 'day_summary_card.dart';
import 'meal_details_dialog.dart';
import 'meal_item_sheet.dart';
import 'week_strip.dart';

/// A client's meal day: a week strip, the day's totals and its meals, with
/// the client's changes marked ([asCoach] picks the wording). The page owns the selected date ([date], null = the client's
/// today) and the URL; this screen reports a new choice through
/// [onDateChanged]. [headerAction] sits above the strip.
class MealDayScreen extends ConsumerStatefulWidget {
  const MealDayScreen({
    super.key,
    required this.clientId,
    this.date,
    required this.onDateChanged,
    required this.asCoach,
    this.headerAction,
  });

  final String clientId;
  final bool asCoach;
  final DateTime? date;
  final ValueChanged<DateTime> onDateChanged;
  final Widget? headerAction;

  @override
  ConsumerState<MealDayScreen> createState() => _MealDayScreenState();
}

class _MealDayScreenState extends ConsumerState<MealDayScreen> {
  /// Monday of the week being browsed with the arrows; null follows [date].
  DateTime? _browsedWeek;

  /// The client's today as the server last reported it.
  DateTime? _today;

  @override
  void didUpdateWidget(MealDayScreen old) {
    super.didUpdateWidget(old);
    if (old.date != widget.date) _browsedWeek = null;
  }

  @override
  Widget build(BuildContext context) {
    final date = widget.date == null ? null : dateOnly(widget.date!);
    final weekKey = _browsedWeek ?? (date == null ? null : weekStart(date));
    final rangeKey = (clientId: widget.clientId, weekStart: weekKey);
    final range = ref.watch(mealDayRangeProvider(rangeKey));
    final loadedRange = range.value;
    if (loadedRange != null) _today = dateOnly(loadedRange.today);
    final today = _today;
    final selected = date ?? today;
    // Without the server's today (range failed) the given date stands in, so
    // the strip stays usable.
    final stripToday = today ?? date;

    final shownWeek =
        weekKey ?? (stripToday == null ? null : weekStart(stripToday));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.headerAction != null)
          Align(alignment: Alignment.centerRight, child: widget.headerAction),
        if (shownWeek != null && stripToday != null)
          WeekStrip(
            weekStart: shownWeek,
            selected: selected,
            today: stripToday,
            plannedDates: {
              for (final d in loadedRange?.days ?? const <MealDaySummary>[])
                dateOnly(d.date),
            },
            onDateChanged: (d) {
              // Picking the date already in the URL won't rebuild with a new
              // date, so leave the browsed week here.
              if (_browsedWeek != null && d == date) {
                setState(() => _browsedWeek = null);
              }
              widget.onDateChanged(d);
            },
            onWeekChanged: (w) => setState(() => _browsedWeek = w),
          ),
        const SizedBox(height: 16),
        if (selected == null)
          switch (range) {
            AsyncValue(:final error?) => _LoadError(
              error: error,
              onRetry: () => ref.invalidate(mealDayRangeProvider(rangeKey)),
            ),
            _ => const _Loading(),
          }
        else ...[
          if (loadedRange == null && range.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _LoadError(
                error: range.error!,
                onRetry: () => ref.invalidate(mealDayRangeProvider(rangeKey)),
              ),
            ),
          _Day(
            clientId: widget.clientId,
            date: selected,
            asCoach: widget.asCoach,
          ),
        ],
      ],
    );
  }
}

class _Day extends ConsumerWidget {
  const _Day({
    required this.clientId,
    required this.date,
    required this.asCoach,
  });

  final String clientId;
  final DateTime date;
  final bool asCoach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final key = (clientId: clientId, date: date);
    final day = ref.watch(clientMealDayProvider(key));
    return switch (day) {
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaySummaryCard(totals: value.totals),
          if (!value.editable) const _LockNote(),
          for (final meal in value.meals) ...[
            const SizedBox(height: 12),
            ClientMealCard(
              meal: meal,
              asCoach: asCoach,
              onItemTap: value.editable
                  ? (item) => showMealItemSheet(
                      context,
                      clientId: clientId,
                      date: date,
                      itemId: item.id,
                      asCoach: asCoach,
                    )
                  : null,
              onAdd: value.editable ? () => _add(context, ref, meal) : null,
              menu: asCoach && value.editable
                  ? _MealMenu(
                      onEdit: () => _editMeal(context, ref, meal),
                      onDelete: () => _deleteMeal(context, ref, meal),
                    )
                  : null,
            ),
          ],
          if (asCoach && value.editable) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('meal-add'),
                onPressed: () => _addMeal(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l.mealAdd),
              ),
            ),
          ],
        ],
      ),
      AsyncValue(:final error?) when _isNoDay(error) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            l.mealDayNone,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTokens.textMuted),
          ),
        ),
      ),
      AsyncValue(:final error?) => _LoadError(
        error: error,
        onRetry: () => ref.invalidate(clientMealDayProvider(key)),
      ),
      _ => const _Loading(),
    };
  }

  /// Picks a food or recipe, asks for its amount and adds it to [meal].
  Future<void> _add(BuildContext context, WidgetRef ref, Meal meal) async {
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final repo = container.read(clientMealPlansRepositoryProvider);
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
    await _run(
      container,
      messenger,
      l,
      () => repo.addItem(clientId, meal.id, request),
    );
  }

  Future<void> _addMeal(BuildContext context, WidgetRef ref) async {
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final request = await showMealDetailsDialog(context);
    if (request == null) return;
    await _run(
      container,
      messenger,
      l,
      () => container
          .read(clientMealPlansRepositoryProvider)
          .addMeal(clientId, date, request),
    );
  }

  Future<void> _editMeal(BuildContext context, WidgetRef ref, Meal meal) async {
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final request = await showMealDetailsDialog(context, initial: meal);
    if (request == null) return;
    await _run(
      container,
      messenger,
      l,
      () => container
          .read(clientMealPlansRepositoryProvider)
          .updateMeal(clientId, meal.id, request),
    );
  }

  Future<void> _deleteMeal(
    BuildContext context,
    WidgetRef ref,
    Meal meal,
  ) async {
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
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
    await _run(
      container,
      messenger,
      l,
      () => container
          .read(clientMealPlansRepositoryProvider)
          .deleteMeal(clientId, meal.id),
    );
  }

  /// Runs [action], then refreshes the day. Everything it needs after the
  /// await is captured up front, so a disposed widget does no harm.
  Future<void> _run(
    ProviderContainer container,
    ScaffoldMessengerState messenger,
    AppLocalizations l,
    Future<Object?> Function() action,
  ) async {
    final key = (clientId: clientId, date: date);
    void refresh() {
      container.invalidate(mealDayRangeProvider);
      container.invalidate(clientMealDayProvider(key));
    }

    try {
      await action();
    } catch (e) {
      // Field errors (items TOO_MANY, name TOO_LONG...) carry the useful
      // message; the day may have changed under us.
      final code = e is! ApiError
          ? 'UNKNOWN'
          : e.fieldErrors.isEmpty
          ? e.code
          : e.fieldErrors.first.code;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(fieldErrorMessage(l, code))));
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

  static bool _isNoDay(Object error) =>
      error is ApiError && error.code == 'MEAL_DAY_NOT_FOUND';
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

class _LockNote extends StatelessWidget {
  const _LockNote();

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
            style: const TextStyle(color: AppTokens.textMuted),
          ),
        ),
      ],
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 32),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          errorMessage(
            l,
            error is ApiError
                ? error as ApiError
                : const ApiError(code: 'UNKNOWN'),
          ),
          style: const TextStyle(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
