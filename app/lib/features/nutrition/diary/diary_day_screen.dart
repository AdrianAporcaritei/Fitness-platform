import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../../reviews/nutrition_feedback_card.dart';
import '../client_plans/add_to_meal_sheet.dart';
import '../client_plans/amount_dialog.dart';
import '../client_plans/client_meal_plans_repository.dart';
import '../client_plans/day_summary_card.dart';
import '../client_plans/meal_card_actions.dart';
import '../client_plans/week_strip.dart';
import 'diary_extra_row.dart';
import 'diary_note_field.dart';
import 'diary_repository.dart';

/// A client's food diary day: a week strip (planned days marked), the eaten
/// totals against the target, the planned meals and extras grouped by meal
/// type, and the day's note. The client logs on loggable days; the coach
/// ([asCoach]) reads, and edits the plan as on the meal day. The page owns
/// the selected date ([date], null = the client's today) and the URL; this
/// screen reports a new choice through [onDateChanged]. [headerAction] sits
/// above the strip.
class DiaryDayScreen extends ConsumerStatefulWidget {
  const DiaryDayScreen({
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
  ConsumerState<DiaryDayScreen> createState() => _DiaryDayScreenState();
}

class _DiaryDayScreenState extends ConsumerState<DiaryDayScreen> {
  /// Monday of the week being browsed with the arrows; null follows [date].
  DateTime? _browsedWeek;

  /// The client's today as the server last reported it.
  DateTime? _today;

  @override
  void didUpdateWidget(DiaryDayScreen old) {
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
    // The coach's strip shows how close each day came to the target.
    final dots = widget.asCoach && shownWeek != null
        ? _dots(
            ref
                .watch(
                  diaryRangeProvider((
                    clientId: widget.clientId,
                    weekStart: shownWeek,
                  )),
                )
                .value,
          )
        : const <DateTime, Color>{};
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
            plannedDates: widget.asCoach
                ? const {}
                : {
                    for (final d
                        in loadedRange?.days ?? const <MealDaySummary>[])
                      dateOnly(d.date),
                  },
            dots: dots,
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
            key: ValueKey(selected),
            clientId: widget.clientId,
            date: selected,
            asCoach: widget.asCoach,
          ),
        ],
      ],
    );
  }
}

/// A dot per day with a target and data: green when the eaten kcal are within
/// 10 % of the target kcal, warning (amber) otherwise.
Map<DateTime, Color> _dots(DiaryRange? range) => {
  for (final d in range?.days ?? const <DiaryDaySummary>[])
    if (d.target case final target? when d.eaten.kcal > 0)
      dateOnly(d.date): (d.eaten.kcal - target.kcal).abs() <= 0.10 * target.kcal
          ? AppTokens.success
          : AppTokens.warning,
};

const _mealTypes = [
  MealType.breakfast,
  MealType.lunch,
  MealType.dinner,
  MealType.snack,
];

/// Diary writes whose error means the day on screen is out of date.
const _reloadCodes = {
  'DAY_NOT_LOGGABLE',
  'DIARY_ENTRY_NOT_FOUND',
  'DIARY_ENTRY_LOCKED',
  'RELATIONSHIP_NOT_ACTIVE',
};

class _Day extends ConsumerStatefulWidget {
  const _Day({
    super.key,
    required this.clientId,
    required this.date,
    required this.asCoach,
  });

  final String clientId;
  final DateTime date;
  final bool asCoach;

  @override
  ConsumerState<_Day> createState() => _DayState();
}

class _DayState extends ConsumerState<_Day> {
  /// The day the last diary write returned, shown until the day loads again.
  DiaryDay? _latest;

  ({String clientId, DateTime date}) get _key =>
      (clientId: widget.clientId, date: widget.date);

  // Kept from the last dependency change: the note field saves while this
  // state is going away, when the context can no longer be looked up.
  late ProviderContainer _container;
  late ScaffoldMessengerState _messenger;
  late AppLocalizations _l;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
    _messenger = ScaffoldMessenger.of(context);
    _l = AppLocalizations.of(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.listen(diaryDayProvider(_key), (_, next) {
      if (next is AsyncData && _latest != null) {
        setState(() => _latest = null);
      }
    });
    final loaded = ref.watch(diaryDayProvider(_key));
    final day = _latest ?? loaded.value;
    if (day != null) return _content(context, l, day);
    return switch (loaded) {
      AsyncValue(:final error?) => _LoadError(
        error: error,
        onRetry: () => ref.invalidate(diaryDayProvider(_key)),
      ),
      _ => const _Loading(),
    };
  }

  Widget _content(BuildContext context, AppLocalizations l, DiaryDay day) {
    final mealDay = day.mealDay;
    final planEditable = mealDay?.editable ?? false;
    final client = !widget.asCoach;
    final loggable = client && day.loggable;
    final date = dateOnly(day.date);
    final today = dateOnly(day.today);
    final String? diaryLine = client && !day.loggable
        ? (date.isAfter(today) ? l.diaryFuture : l.diaryLocked)
        : null;
    final sections = _sections(day, loggable);
    // Ticking has its own flag: the server lets a client tick any loggable
    // plan day while the coach relationship is ACTIVE, past the 6b window.
    final tickNeedsCoach = loggable && mealDay != null && !day.mealsTickable;
    final eatenTick = widget.asCoach || !loggable
        ? EatenTick.readOnly
        : EatenTick.checkbox;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DaySummaryCard(
          totals: day.totals.eaten,
          target: day.target,
          planned: day.totals.planned,
        ),
        NutritionFeedbackCard(
          clientId: widget.clientId,
          date: widget.date,
          asCoach: widget.asCoach,
        ),
        if (diaryLine != null)
          _MutedLine(
            icon: date.isAfter(today) ? Icons.schedule : Icons.lock_outline,
            text: diaryLine,
            info: true,
          )
        else if (tickNeedsCoach)
          _MutedLine(
            icon: Icons.lock_outline,
            text: l.diaryTickNeedsCoach,
            info: true,
          )
        else if (mealDay != null && !planEditable)
          const MealDayLockNote(),
        for (final s in sections) ...[
          const SizedBox(height: 16),
          _Section(
            key: Key('diary-section-${s.type.json}'),
            title: _sectionTitle(l, s.type),
            children: [
              for (final meal in s.meals)
                PlannedMealCard(
                  clientId: widget.clientId,
                  date: widget.date,
                  asCoach: widget.asCoach,
                  meal: meal,
                  editable: planEditable,
                  eatenTick: eatenTick,
                  onEaten: day.mealsTickable
                      ? (eaten) => _tick(day, meal, eaten)
                      : null,
                ),
              for (final e in s.extras)
                DiaryExtraRow(
                  entry: e,
                  onChangeAmount: loggable && e.editable
                      ? () => _changeAmount(e)
                      : null,
                  onMove: loggable ? () => _move(e) : null,
                  onDelete: loggable ? () => _delete(e) : null,
                ),
              if (loggable)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: Key('diary-add-${s.type.json}'),
                    onPressed: () => _add(s.type),
                    icon: const Icon(Icons.add),
                    label: Text(l.diaryAdd),
                  ),
                ),
            ],
          ),
        ],
        if (mealDay == null && sections.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                l.mealDayNone,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.muted,
              ),
            ),
          ),
        if (widget.asCoach && mealDay != null && planEditable) ...[
          const SizedBox(height: 12),
          AddMealButton(clientId: widget.clientId, date: widget.date),
        ],
        const SizedBox(height: 16),
        DiaryNoteField(notes: day.notes, onSave: loggable ? _saveNotes : null),
      ],
    );
  }

  /// The meal types to show, each with its planned meals and extras. Empty
  /// ones only show on loggable days (for + Add).
  static List<({MealType type, List<Meal> meals, List<DiaryEntry> extras})>
  _sections(DiaryDay day, bool loggable) {
    final result =
        <({MealType type, List<Meal> meals, List<DiaryEntry> extras})>[];
    for (final type in _mealTypes) {
      final meals = (day.mealDay?.meals ?? const <Meal>[])
          .where((m) => m.mealType == type)
          .toList();
      final extras = day.extras.where((e) => e.mealType == type).toList();
      if (loggable || meals.isNotEmpty || extras.isNotEmpty) {
        result.add((type: type, meals: meals, extras: extras));
      }
    }
    return result;
  }

  static String _sectionTitle(AppLocalizations l, MealType t) => switch (t) {
    MealType.breakfast => l.diaryBreakfast,
    MealType.lunch => l.diaryLunch,
    MealType.dinner => l.diaryDinner,
    MealType.snack => l.diarySnack,
    MealType.$unknown => '',
  };

  /// Picks a food or recipe, asks for its amount and logs it under [type].
  Future<void> _add(MealType type) async {
    final choice = await showAddToMealSheet(context);
    if (choice == null || !mounted) return;
    final DiaryEntryRequest request;
    switch (choice) {
      case AddFood(:final food):
        final amount = await showFoodAmountDialog(
          context,
          foodName: food.name,
          portionName: food.portionName,
          portionG: food.portionG?.toDouble(),
        );
        if (amount == null || !mounted) return;
        request = DiaryEntryRequest(
          mealType: type,
          foodId: food.id,
          quantityG: amount.quantityG,
          portionCount: amount.portionCount,
        );
      case AddRecipe(:final recipe):
        final servings = await showServingsDialog(context);
        if (servings == null || !mounted) return;
        request = DiaryEntryRequest(
          mealType: type,
          recipeId: recipe.id,
          servings: servings,
        );
    }
    await _write(
      (repo) => repo.addEntry(widget.clientId, widget.date, request),
    );
  }

  Future<void> _changeAmount(DiaryEntry e) async {
    final l = AppLocalizations.of(context);
    final DiaryEntryPatchRequest patch;
    if (e.kind == MealItemKind.recipe) {
      final servings = await showServingsDialog(
        context,
        initial: e.servings,
        confirmLabel: l.save,
      );
      if (servings == null || !mounted) return;
      patch = DiaryEntryPatchRequest(servings: servings);
    } else {
      // The entry keeps no portion name; its portion size follows from the
      // logged grams.
      final count = e.portionCount;
      final grams = e.quantityG;
      final amount = await showFoodAmountDialog(
        context,
        foodName: e.name,
        portionName: count == null ? null : l.diaryPortionUnit,
        portionG: count == null || grams == null || count <= 0
            ? null
            : grams / count,
        initialQuantityG: grams,
        initialPortionCount: count,
        confirmLabel: l.save,
      );
      if (amount == null || !mounted) return;
      patch = DiaryEntryPatchRequest(
        quantityG: amount.quantityG,
        portionCount: amount.portionCount,
      );
    }
    await _write(
      (repo) => repo.patchEntry(widget.clientId, widget.date, e.id, patch),
    );
  }

  Future<void> _move(DiaryEntry e) async {
    final l = AppLocalizations.of(context);
    final type = await showDialog<MealType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.diaryMoveTo),
        children: [
          for (final t in _mealTypes)
            if (t != e.mealType)
              SimpleDialogOption(
                key: Key('diary-move-${t.json}'),
                onPressed: () => Navigator.of(context).pop(t),
                child: Text(_sectionTitle(l, t)),
              ),
        ],
      ),
    );
    if (type == null || !mounted) return;
    await _write(
      (repo) => repo.patchEntry(
        widget.clientId,
        widget.date,
        e.id,
        DiaryEntryPatchRequest(mealType: type),
      ),
    );
  }

  /// Ticks or unticks [meal] at once and saves; a failure restores [day].
  Future<void> _tick(DiaryDay day, Meal meal, bool eaten) async {
    final previous = _latest;
    final plan = day.mealDay!;
    setState(
      () => _latest = day.copyWith(
        mealDay: plan.copyWith(
          meals: [
            for (final m in plan.meals)
              m.id == meal.id
                  ? m.copyWith(eatenAt: eaten ? DateTime.now().toUtc() : null)
                  : m,
          ],
        ),
      ),
    );
    final ok = await _write(
      (repo) => repo.setEaten(widget.clientId, widget.date, meal.id, eaten),
    );
    if (!ok && mounted) setState(() => _latest = previous);
  }

  Future<void> _delete(DiaryEntry e) =>
      _write((repo) => repo.deleteEntry(widget.clientId, widget.date, e.id));

  Future<bool> _saveNotes(String? notes) =>
      _write((repo) => repo.saveNotes(widget.clientId, widget.date, notes));

  /// Runs a diary write and shows the day it returns; false when it failed.
  /// Errors show in a snackbar; those meaning the day changed under us reload
  /// it.
  Future<bool> _write(
    Future<DiaryDay> Function(DiaryRepository repo) call,
  ) async {
    final container = _container;
    final messenger = _messenger;
    final l = _l;
    final key = _key;
    try {
      final day = await call(container.read(diaryRepositoryProvider));
      container.invalidate(diaryRangeProvider);
      if (mounted) setState(() => _latest = day);
      return true;
    } catch (e) {
      showAppSnackOn(
        messenger,
        detailedErrorMessage(l, e),
        kind: SnackKind.error,
      );
      if (e is ApiError && _reloadCodes.contains(e.code)) {
        container.invalidate(diaryDayProvider(key));
      }
      return false;
    }
  }
}

/// One meal type of the day: its title, then its planned meals, extras and
/// add button.
class _Section extends StatelessWidget {
  const _Section({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      for (final child in children) ...[const SizedBox(height: 8), child],
    ],
  );
}

class _MutedLine extends StatelessWidget {
  const _MutedLine({required this.icon, required this.text, this.info = false});

  final IconData icon;
  final String text;

  /// The locked / future line reads as information, in the info colour.
  final bool info;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: info ? AppTokens.info : AppTokens.textMuted,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: info
                ? Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppTokens.info)
                : Theme.of(context).textTheme.bodyMedium?.muted,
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
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
