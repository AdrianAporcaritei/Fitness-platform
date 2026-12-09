import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/util/decimal.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../coach/workouts/library/draft_text_field.dart';
import '../foods/food_amount_input.dart';
import '../foods/food_item_row.dart';
import '../foods/food_picker_sheet.dart';
import '../foods/nutrition_format.dart';
import '../foods/picker_sheet_scaffold.dart';
import '../meal_plans/meal_day_view.dart';
import '../recipes/recipe_draft.dart';
import '../diary/diary_repository.dart';
import 'amount_dialog.dart';
import 'client_meal_plans_repository.dart';

/// Opens the edit sheet of one meal item (full height on phones, dialog-sized
/// on wide screens). The sheet works on the latest day the server returned;
/// closing it reloads the day it was opened from.
Future<void> showMealItemSheet(
  BuildContext context, {
  required String clientId,
  required DateTime date,
  required String itemId,
  required bool asCoach,
}) async {
  final container = ProviderScope.containerOf(context);
  await showPickerSheet<void>(
    context,
    _MealItemSheet(
      clientId: clientId,
      date: date,
      itemId: itemId,
      asCoach: asCoach,
    ),
  );
  final key = (clientId: clientId, date: date);
  container
    ..invalidate(clientMealDayProvider(key))
    ..invalidate(diaryDayProvider(key));
}

/// Day loads that close the sheet: the day can no longer be changed, or the
/// item is gone.
const _closingCodes = {'DAY_LOCKED', 'MEAL_ITEM_NOT_FOUND'};

class _MealItemSheet extends ConsumerStatefulWidget {
  const _MealItemSheet({
    required this.clientId,
    required this.date,
    required this.itemId,
    required this.asCoach,
  });

  final String clientId;
  final DateTime date;
  final String itemId;
  final bool asCoach;

  @override
  ConsumerState<_MealItemSheet> createState() => _MealItemSheetState();
}

class _MealItemSheetState extends ConsumerState<_MealItemSheet> {
  /// The newest day a response returned; until then the loaded day.
  ClientMealDay? _latest;
  var _closing = false;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final ScaffoldMessengerState _outer = ScaffoldMessenger.of(context);
  // Resolved up front: an edit that finishes after the sheet closed still
  // invalidates providers through it.
  late final ProviderContainer _container;
  late final ClientMealPlansRepository _repo = ref.read(
    clientMealPlansRepositoryProvider,
  );

  ({String clientId, DateTime date}) get _key =>
      (clientId: widget.clientId, date: widget.date);

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  var _initialised = false;
  late bool _inPortions;
  late String _amountText;
  late String _servingsText;
  String? _amountError;
  String? _servingsError;

  MealItem? _find(ClientMealDay? day) {
    if (day == null) return null;
    for (final meal in day.meals) {
      for (final item in meal.items) {
        if (item.id == widget.itemId) return item;
      }
    }
    return null;
  }

  void _initFields(MealItem item) {
    _initialised = true;
    final separator = nutritionNumber(context).symbols.DECIMAL_SEP;
    final portions =
        item.portionCount != null &&
        item.portionName != null &&
        item.portionG != null;
    _inPortions = portions;
    _amountText = amountToText(
      (portions ? item.portionCount : item.quantityG) ?? 0,
      separator,
    );
    _servingsText = amountToText(item.servings ?? 1, separator);
  }

  /// Edits run one after another: a blur-triggered save followed at once by a
  /// tap on another control must not drop the tap.
  Future<void> _queue = Future.value();

  /// Runs an edit once the earlier ones are done; on success the sheet shows
  /// the returned day. Returns whether it succeeded.
  Future<bool> _run(Future<ClientMealDay> Function() call) {
    final done = _queue.then((_) => _exec(call));
    // Whatever an edit throws, the next one still runs.
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<bool> _exec(Future<ClientMealDay> Function() call) async {
    if (_closing) return false;
    try {
      final day = await call();
      // Also when the sheet was closed meanwhile (its close-time reload may
      // have been served before this edit landed): the week totals and the
      // diary under the sheet changed.
      _container
        ..invalidate(mealDayRangeProvider)
        ..invalidate(diaryDayProvider(_key))
        ..invalidate(diaryRangeProvider);
      if (!mounted) return true;
      setState(() => _latest = day);
      return true;
    } on ApiError catch (e) {
      if (!mounted) return false;
      final message = detailedErrorMessage(AppLocalizations.of(context), e);
      if (_closingCodes.contains(e.code)) {
        _container.invalidate(mealDayRangeProvider);
        showAppSnackOn(_outer, message, kind: SnackKind.error);
        _close();
      } else {
        final inner = _messenger.currentState;
        if (inner != null) {
          showAppSnackOn(inner, message, kind: SnackKind.error);
        }
      }
      return false;
    } catch (_) {
      // A response that doesn't decode: show the generic message.
      if (!mounted) return false;
      final inner = _messenger.currentState;
      if (inner != null) {
        showAppSnackOn(
          inner,
          errorMessage(
            AppLocalizations.of(context),
            const ApiError(code: 'UNKNOWN'),
          ),
          kind: SnackKind.error,
        );
      }
      return false;
    }
  }

  /// The only way the sheet closes itself, so it pops at most once.
  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  Future<void> _saveFoodAmount(MealItem item) async {
    final l = AppLocalizations.of(context);
    final errors = <String, String>{};
    final amount = parseFoodAmount(
      amountText: _amountText,
      inPortions: _inPortions,
      portionG: item.portionG?.toDouble(),
      path: 'amount',
      errors: errors,
    );
    if (amount == null) {
      setState(() => _amountError = fieldErrorMessage(l, errors.values.first));
      return;
    }
    await _run(
      () => _repo.patchItem(
        widget.clientId,
        item.id,
        MealItemPatch(
          quantityG: amount.quantityG,
          portionCount: amount.portionCount,
        ),
      ),
    );
  }

  Future<void> _saveServings(MealItem item) async {
    final l = AppLocalizations.of(context);
    final text = _servingsText.trim();
    final value = parseDecimal(text);
    final servings = value == null ? null : roundTo(value, 2);
    if (text.isEmpty || servings == null || servings < 0.25 || servings > 20) {
      setState(
        () => _servingsError = fieldErrorMessage(
          l,
          text.isEmpty ? 'REQUIRED' : 'OUT_OF_RANGE',
        ),
      );
      return;
    }
    await _run(
      () => _repo.patchItem(
        widget.clientId,
        item.id,
        MealItemPatch(servings: servings),
      ),
    );
  }

  Future<void> _setRemoved(MealItem item, bool removed) async {
    final ok = await _run(
      () => _repo.patchItem(
        widget.clientId,
        item.id,
        MealItemPatch(removed: removed),
      ),
    );
    if (ok && removed && mounted) _close();
  }

  Future<void> _delete(MealItem item, String title) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.mealSheetDeleteTitle,
      body: l.mealSheetDeleteBody(title),
      confirmLabel: l.mealSheetDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await _run(() => _repo.deleteItem(widget.clientId, item.id));
    if (ok && mounted) _close();
  }

  Future<void> _addIngredient(MealItem item) async {
    final food = await showFoodPickerSheet(
      context,
      clientId: widget.asCoach ? widget.clientId : null,
    );
    if (food == null || !mounted) return;
    final amount = await showFoodAmountDialog(
      context,
      foodName: food.name,
      portionName: food.portionName,
      portionG: food.portionG?.toDouble(),
    );
    if (amount == null || !mounted) return;
    await _run(
      () => _repo.addIngredient(
        widget.clientId,
        item.id,
        MealItemIngredientAdd(
          foodId: food.id,
          quantityG: amount.quantityG,
          portionCount: amount.portionCount,
        ),
      ),
    );
  }

  Future<void> _patchIngredient(
    MealItemIngredient ingredient,
    MealItemIngredientPatch body,
  ) => _run(() => _repo.patchIngredient(widget.clientId, ingredient.id, body));

  Future<void> _deleteIngredient(MealItemIngredient ingredient) =>
      _run(() => _repo.deleteIngredient(widget.clientId, ingredient.id));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loaded = ref
        .watch(
          clientMealDayProvider((clientId: widget.clientId, date: widget.date)),
        )
        .value;
    final day = _latest ?? loaded;
    final item = _find(day);
    Widget body;
    if (day == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (item == null) {
      // The item is gone (deleted elsewhere): nothing left to edit.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
      body = const SizedBox.shrink();
    } else {
      if (!_initialised) _initFields(item);
      body = _content(context, l, item);
    }
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(backgroundColor: Colors.transparent, body: body),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l, MealItem item) {
    final n = nutritionNumber(context);
    final isRecipe = item.kind == MealItemKind.recipe;
    final title = (isRecipe ? item.recipeTitle : item.foodName) ?? '';
    final nutrients = item.nutrients;
    final tags = [
      ...mealItemTags(
        l,
        isRecipe: isRecipe,
        foodOwner: item.foodOwner,
        foodDeleted: item.foodDeleted ?? false,
        recipeDeleted: item.recipeDeleted ?? false,
      ),
      ...mealChangeTags(
        l,
        addedByClient: item.addedByClient,
        removed: item.removed,
        asCoach: widget.asCoach,
      ),
    ];
    final canToggleRemoved = !widget.asCoach && !item.addedByClient;
    final canDelete = widget.asCoach || item.addedByClient;
    final editable = !item.removed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: ItemTitle(
                  title: title,
                  tags: tags,
                  struck: item.removed,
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
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${n.format(nutrients.kcal)} kcal',
                key: const Key('sheet-kcal'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                macroLine(
                  l,
                  n,
                  protein: nutrients.proteinG.toDouble(),
                  carbs: nutrients.carbsG.toDouble(),
                  fat: nutrients.fatG.toDouble(),
                  fibre: nutrients.fibreG.toDouble(),
                ),
                style: Theme.of(context).textTheme.bodyMedium?.muted,
              ),
              const SizedBox(height: 16),
              if (isRecipe)
                ..._recipeEditor(context, l, item, editable)
              else
                ..._foodEditor(l, item, editable),
            ],
          ),
        ),
        if (canToggleRemoved || canDelete)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canToggleRemoved && !item.removed)
                  OutlinedButton(
                    onPressed: () => _setRemoved(item, true),
                    child: Text(l.mealSheetRemoveFromMeal),
                  ),
                if (canToggleRemoved && item.removed)
                  OutlinedButton(
                    onPressed: () => _setRemoved(item, false),
                    child: Text(l.mealSheetPutBack),
                  ),
                if (canDelete)
                  OutlinedButton(
                    onPressed: () => _delete(item, title),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTokens.errorText,
                    ),
                    child: Text(l.mealSheetDelete),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _foodEditor(AppLocalizations l, MealItem item, bool enabled) => [
    FoodAmountInput(
      amountText: _amountText,
      inPortions: _inPortions,
      portionName: item.portionName,
      portionG: item.portionG?.toDouble(),
      errorText: _amountError,
      enabled: enabled,
      onAmountChanged: (v) => setState(() {
        _amountText = v;
        _amountError = null;
      }),
      onUnitChanged: (v) => setState(() {
        _inPortions = v;
        _amountError = null;
      }),
    ),
    const SizedBox(height: 12),
    Align(
      alignment: Alignment.centerLeft,
      child: FilledButton(
        onPressed: enabled ? () => _saveFoodAmount(item) : null,
        child: Text(l.save),
      ),
    ),
  ];

  List<Widget> _recipeEditor(
    BuildContext context,
    AppLocalizations l,
    MealItem item,
    bool enabled,
  ) {
    return [
      Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 112,
            child: DraftTextField(
              value: _servingsText,
              enabled: enabled,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                isDense: true,
                labelText: l.mealItemServingsField,
                errorText: _servingsError,
              ),
              onChanged: (v) => setState(() {
                _servingsText = v;
                _servingsError = null;
              }),
            ),
          ),
          FilledButton(
            onPressed: enabled ? () => _saveServings(item) : null,
            child: Text(l.save),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text(l.recipeIngredients, style: Theme.of(context).textTheme.titleSmall),
      for (final ingredient in item.ingredients) ...[
        const Divider(height: 24),
        _IngredientRow(
          key: ValueKey(ingredient.id),
          ingredient: ingredient,
          asCoach: widget.asCoach,
          onAmount: (g) => _patchIngredient(
            ingredient,
            MealItemIngredientPatch(quantityG: g),
          ),
          onRemoved: (removed) => _patchIngredient(
            ingredient,
            MealItemIngredientPatch(removed: removed),
          ),
          onDelete: () => _deleteIngredient(ingredient),
        ),
      ],
      if (!item.removed)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _addIngredient(item),
            child: Text(l.mealSheetAddIngredient),
          ),
        ),
    ];
  }
}

class _IngredientRow extends StatefulWidget {
  const _IngredientRow({
    super.key,
    required this.ingredient,
    required this.asCoach,
    required this.onAmount,
    required this.onRemoved,
    required this.onDelete,
  });

  final MealItemIngredient ingredient;
  final bool asCoach;
  final ValueChanged<double> onAmount;
  final ValueChanged<bool> onRemoved;
  final VoidCallback onDelete;

  @override
  State<_IngredientRow> createState() => _IngredientRowState();
}

class _IngredientRowState extends State<_IngredientRow> {
  final _focus = FocusNode();
  final _controller = TextEditingController();
  String? _error;
  var _textSet = false;

  double get _current => widget.ingredient.quantityG.toDouble();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _submit();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_textSet) _showCurrent();
  }

  @override
  void didUpdateWidget(_IngredientRow old) {
    super.didUpdateWidget(old);
    if (old.ingredient.quantityG != widget.ingredient.quantityG &&
        !_focus.hasFocus) {
      _showCurrent();
    }
  }

  void _showCurrent() {
    _textSet = true;
    _controller.text = amountToText(
      _current,
      nutritionNumber(context).symbols.DECIMAL_SEP,
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Saves the typed grams when they changed and are valid.
  void _submit() {
    final l = AppLocalizations.of(context);
    final errors = <String, String>{};
    final amount = parseFoodAmount(
      amountText: _controller.text,
      inPortions: false,
      portionG: null,
      path: 'amount',
      errors: errors,
    );
    if (amount == null) {
      setState(() => _error = fieldErrorMessage(l, errors.values.first));
      return;
    }
    setState(() => _error = null);
    if (amount.quantityG != _current) widget.onAmount(amount.quantityG!);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final i = widget.ingredient;
    final tags = [
      ...mealItemTags(
        l,
        isRecipe: false,
        foodOwner: i.foodOwner,
        foodDeleted: i.foodDeleted,
        recipeDeleted: false,
      ),
      ...mealChangeTags(
        l,
        addedByClient: i.addedByClient,
        removed: i.removed,
        asCoach: widget.asCoach,
      ),
    ];
    final plannedAmount =
        i.originalQuantityG != null && i.originalQuantityG != i.quantityG;
    // A client can only switch a planned ingredient off; anything else they
    // added, or any ingredient for the coach, is deleted.
    final useSwitch = !widget.asCoach && !i.addedByClient;
    return Opacity(
      opacity: i.removed ? 0.5 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ItemTitle(title: i.foodName, tags: tags, struck: i.removed),
                Text(
                  '${n.format(i.nutrients.kcal)} kcal',
                  style: Theme.of(context).textTheme.bodyMedium?.muted,
                ),
                if (plannedAmount && !i.removed)
                  ChangedAmount(
                    current: '${n.format(i.quantityG)} g',
                    planned: '${n.format(i.originalQuantityG)} g',
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: !i.removed,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              // No onSubmitted: the done action unfocuses the field and the
              // focus listener saves, so Enter sends one request.
              decoration: InputDecoration(
                isDense: true,
                suffixText: 'g',
                errorText: _error,
                errorMaxLines: 4,
              ),
            ),
          ),
          if (useSwitch)
            Tooltip(
              message: l.mealSheetIncludeIngredient,
              child: Switch(
                value: !i.removed,
                onChanged: (include) => widget.onRemoved(!include),
              ),
            )
          else
            IconButton(
              tooltip: l.recipeRemoveIngredient,
              color: AppTokens.errorText,
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
    );
  }
}
