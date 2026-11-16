import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../coach/workouts/library/draft_text_field.dart';
import '../../coach/workouts/library/unsaved_changes.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../foods/food_picker_sheet.dart';
import '../foods/nutrition_format.dart';
import '../meal_plans/meal_card_editor.dart';
import '../meal_plans/meal_day_draft.dart';
import '../meal_plans/meal_day_view.dart';
import '../meal_plans/meal_plans_repository.dart';
import '../recipes/recipe_picker_sheet.dart';
import 'nutrition_tabs.dart';

/// `meals[m].field` and `meals[m].items[k].field` error paths.
final _mealPath = RegExp(r'^meals\[(\d+)\]\.(\w+)$');
final _itemPath = RegExp(r'^meals\[(\d+)\]\.items\[(\d+)\]\.(\w+)$');

const _mealFields = {'name', 'timeOfDay', 'time', 'mealType', 'items'};

/// Edit one day of a meal-plan template: notes, meals and their items. The
/// whole day is saved at once. [dayIndex] is zero-based.
class MealDayEditorPage extends ConsumerStatefulWidget {
  const MealDayEditorPage({
    super.key,
    required this.id,
    required this.dayIndex,
  });

  final String id;
  final int dayIndex;

  @override
  ConsumerState<MealDayEditorPage> createState() => _MealDayEditorPageState();
}

class _MealDayEditorPageState extends ConsumerState<MealDayEditorPage>
    with UnsavedChangesReporter {
  /// The edited day; null until the plan has loaded.
  MealDayDraft? _draft;

  /// The draft as last loaded or saved (for "changed since load").
  MealDayDraft? _loaded;

  /// The plan as last loaded or saved: its name and the day's totals.
  MealPlan? _plan;

  bool _saving = false;

  /// Field path (server paths) to error code, from the last save attempt.
  Map<String, String> _errors = const {};

  /// An error with no field on screen.
  String? _formError;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(MealDayEditorPage old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.dayIndex != widget.dayIndex) _reset();
  }

  void _reset() {
    _draft = _loaded = null;
    _plan = null;
    _errors = const {};
    _formError = null;
  }

  String get _separator => nutritionNumber(context).symbols.DECIMAL_SEP;

  MealPlanDay? get _day {
    final days = _plan?.days ?? const <MealPlanDay>[];
    return widget.dayIndex < days.length ? days[widget.dayIndex] : null;
  }

  @override
  bool get hasUnsavedChanges {
    final draft = _draft;
    final loaded = _loaded;
    return draft != null && loaded != null && !draft.sameContentAs(loaded);
  }

  // ---------------------------------------------------------------- editing

  /// Applies [op] to the draft and drops the errors it makes stale: the
  /// error of [field], every error starting with [prefix], or every meal and
  /// item error when the structure changed (their paths are positions at the
  /// time of sending).
  void _edit(
    MealDayDraft Function(MealDayDraft) op, {
    String? field,
    String? prefix,
  }) {
    final draft = _draft;
    if (draft == null || _saving) return;
    setState(() {
      _draft = op(draft);
      _errors = {
        for (final MapEntry(:key, :value) in _errors.entries)
          if (field == null && prefix == null
              ? !key.startsWith('meals')
              : key != field && !(prefix != null && key.startsWith(prefix)))
            key: value,
      };
    });
  }

  void _editMeal(
    int index,
    MealDraft Function(MealDraft) op, {
    String? field,
    String? prefix,
  }) => _edit((d) => d.updateMeal(index, op), field: field, prefix: prefix);

  Future<void> _addFood(int meal) async {
    final food = await showFoodPickerSheet(context);
    if (food == null || !mounted) return;
    _editMeal(meal, (m) => m.addItem(MealItemDraft.fromFood(food)));
  }

  Future<void> _addRecipe(int meal) async {
    final recipe = await showRecipePickerSheet(context);
    if (recipe == null || !mounted) return;
    _editMeal(meal, (m) => m.addItem(MealItemDraft.fromRecipe(recipe)));
  }

  // ----------------------------------------------------------------- saving

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null || _saving) return;
    final local = <String, String>{};
    final body = draft.toRequest(local);
    if (body == null) {
      setState(() {
        _errors = local;
        _formError = null;
      });
      return;
    }
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final separator = _separator;
    setState(() {
      _saving = true;
      _errors = const {};
      _formError = null;
    });
    try {
      final saved = await ref
          .read(mealPlansRepositoryProvider)
          .saveDay(widget.id, widget.dayIndex, body);
      if (!mounted) return;
      ref
        ..invalidate(mealPlanProvider(widget.id))
        ..invalidate(mealPlanListProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.mealDaySaved)));
      final day = widget.dayIndex < saved.days.length
          ? saved.days[widget.dayIndex]
          : null;
      setState(() {
        _plan = saved;
        if (day != null) {
          _draft = _loaded = MealDayDraft.fromDay(
            day,
            decimalSeparator: separator,
          );
        }
      });
    } on ApiError catch (e) {
      if (mounted) _showServerErrors(l, e);
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError = errorMessage(l, const ApiError(code: 'UNKNOWN')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Field errors go under their field or item; the rest (and errors without
  /// a field) into the banner.
  void _showServerErrors(AppLocalizations l, ApiError e) {
    final draft = _draft!;
    final shown = <String, String>{};
    String? hidden;
    for (final f in e.fieldErrors) {
      if (_isShownPath(draft, f.field)) {
        shown[f.field] = f.code;
      } else {
        hidden ??= f.code;
      }
    }
    setState(() {
      _errors = shown;
      _formError = e.fieldErrors.isEmpty
          ? errorMessage(l, e)
          : hidden == null
          ? null
          : fieldErrorMessage(l, hidden);
    });
  }

  bool _isShownPath(MealDayDraft d, String path) {
    if (path == 'notes' || path == 'meals') return true;
    final meal = _mealPath.firstMatch(path);
    if (meal != null) {
      return int.parse(meal[1]!) < d.meals.length &&
          _mealFields.contains(meal[2]);
    }
    final item = _itemPath.firstMatch(path);
    if (item == null) return false;
    final m = int.parse(item[1]!);
    return m < d.meals.length &&
        int.parse(item[2]!) < d.meals[m].items.length &&
        mealItemErrorFields.contains(item[3]);
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(mealPlanProvider(widget.id));
    final plan = result.value;
    // First load only; a save refreshes the draft itself.
    if (_draft == null && plan != null) {
      _plan = plan;
      final day = _day;
      if (day != null) {
        _draft = _loaded = MealDayDraft.fromDay(
          day,
          decimalSeparator: _separator,
        );
      }
    }
    reportUnsavedChanges();
    final draft = _draft;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const NutritionTabs(location: Routes.coachMealPlans),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(l, canSave: draft != null && !_saving),
                    const SizedBox(height: 12),
                    if (draft != null)
                      ..._form(context, l, draft)
                    else if (plan != null)
                      _missing(l, const ApiError(code: 'MEAL_PLAN_NOT_FOUND'))
                    else if (result.hasError && !result.isLoading)
                      _loadError(l, result.error)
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

  Widget _header(AppLocalizations l, {required bool canSave}) {
    final plan = _plan;
    return Row(
      children: [
        IconButton(
          tooltip: l.mealDayBackToPlan,
          onPressed: () => context.go(Routes.coachMealPlan(widget.id)),
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            plan == null
                ? l.mealPlanDayLabel(widget.dayIndex + 1)
                : l.mealDayEditorTitle(widget.dayIndex + 1, plan.name),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: canSave ? _save : null,
          child: _saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
    );
  }

  /// The plan or the day does not exist: the message and a way back.
  Widget _missing(AppLocalizations l, ApiError e) => ListMessage(
    icon: Icons.search_off,
    title: errorMessage(l, e),
    action: TextButton(
      onPressed: () => context.go(Routes.coachMealPlan(widget.id)),
      child: Text(l.mealDayBackToPlan),
    ),
  );

  Widget _loadError(AppLocalizations l, Object? error) {
    final e = error is ApiError ? error : const ApiError(code: 'UNKNOWN');
    if (e.code == 'MEAL_PLAN_NOT_FOUND') return _missing(l, e);
    return ListMessage(
      icon: Icons.cloud_off_outlined,
      title: errorMessage(l, e),
      action: OutlinedButton(
        onPressed: () => ref.invalidate(mealPlanProvider(widget.id)),
        child: Text(l.retry),
      ),
    );
  }

  List<Widget> _form(BuildContext context, AppLocalizations l, MealDayDraft d) {
    final notesCode = _errors['notes'];
    final mealsCode = _errors['meals'];
    final formError = _formError;
    final count = d.meals.length;
    return [
      if (formError != null) ...[
        FormErrorBanner(formError),
        const SizedBox(height: 16),
      ],
      DraftTextField(
        key: const ValueKey('notes'),
        value: d.notes,
        enabled: !_saving,
        keyboardType: TextInputType.multiline,
        minLines: 2,
        maxLines: 6,
        onChanged: (v) => _edit((d) => d.copyWith(notes: v), field: 'notes'),
        decoration: InputDecoration(
          labelText: l.mealDayNotes,
          alignLabelWithHint: true,
          errorText: notesCode == null ? null : fieldErrorMessage(l, notesCode),
          errorMaxLines: 3,
        ),
      ),
      if (mealsCode != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            fieldErrorMessage(l, mealsCode),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      for (var i = 0; i < count; i++) ...[
        const SizedBox(height: 12),
        MealCardEditor(
          key: ValueKey(d.meals[i].key),
          meal: d.meals[i],
          index: i,
          errors: _errors,
          enabled: !_saving,
          onEdit: (op, {field, prefix}) =>
              _editMeal(i, op, field: field, prefix: prefix),
          onRemove: () => _edit((d) => d.removeMeal(i)),
          onMoveUp: i == 0 ? null : () => _edit((d) => d.moveMeal(i, i - 1)),
          onMoveDown: i == count - 1
              ? null
              : () => _edit((d) => d.moveMeal(i, i + 1)),
          onAddFood: () => _addFood(i),
          onAddRecipe: () => _addRecipe(i),
        ),
      ],
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _saving || count >= maxMealsPerDay
              ? null
              : () => _edit((d) => d.addMeal()),
          icon: const Icon(Icons.add),
          label: Text(l.mealAdd),
        ),
      ),
      const SizedBox(height: 24),
      _totals(context, l),
    ];
  }

  Widget _totals(BuildContext context, AppLocalizations l) {
    final n = nutritionNumber(context);
    final day = _day;
    const muted = TextStyle(color: AppTokens.textMuted);
    return Container(
      key: const ValueKey('day-totals'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            l.mealPlanDayTotal,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (day == null || hasUnsavedChanges)
            Text(l.mealDayTotalsOnSave, style: muted)
          else
            Text(nutrientsSummary(l, n, day.totals)),
        ],
      ),
    );
  }
}
