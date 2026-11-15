import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/web/leave_warning.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../coach/workouts/library/draft_text_field.dart';
import '../../coach/workouts/library/unsaved_changes.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../foods/food_picker_sheet.dart';
import '../foods/nutrition_format.dart';
import '../recipes/ingredient_row.dart';
import '../recipes/recipe_draft.dart';
import '../recipes/recipes_repository.dart';
import 'nutrition_tabs.dart';

/// Below this width Servings, Prep and Cook stack instead of sharing a row.
const _narrowFields = 390.0;

/// `ingredients[i].field` error paths.
final _ingredientPath = RegExp(r'^ingredients\[(\d+)\]\.(\w+)$');

const _fieldPaths = {
  'title',
  'servings',
  'prepMinutes',
  'cookMinutes',
  'description',
  'instructions',
  'ingredients',
};

/// Create ([id] null) or edit one of the coach's recipes.
class RecipeEditorPage extends ConsumerStatefulWidget {
  const RecipeEditorPage({super.key, this.id});

  final String? id;

  @override
  ConsumerState<RecipeEditorPage> createState() => _RecipeEditorPageState();
}

class _RecipeEditorPageState extends ConsumerState<RecipeEditorPage> {
  /// The edited recipe; null until an existing recipe has loaded.
  RecipeDraft? _draft;

  /// The draft as last loaded or saved (for "changed since load").
  RecipeDraft? _loaded;

  /// The recipe as last loaded or saved: its per-serving values.
  Recipe? _recipe;

  bool _saving = false;

  /// Field path (server paths) to error code, from the last save attempt.
  Map<String, String> _errors = const {};

  /// An error with no field on screen.
  String? _formError;

  /// Kept from [initState]: `ref` cannot be used in [dispose].
  late final UnsavedChanges _unsaved;

  @override
  void initState() {
    super.initState();
    _unsaved = ref.read(unsavedChangesProvider.notifier);
    _reset();
  }

  @override
  void didUpdateWidget(RecipeEditorPage old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) _reset();
  }

  @override
  void dispose() {
    // A provider cannot change while the tree is being finalized: drop the
    // browser warning now and clear the flag right after.
    setLeaveWarning(false);
    final unsaved = _unsaved;
    Future.microtask(() => unsaved.set(false));
    super.dispose();
  }

  void _reset() {
    _draft = _loaded = widget.id == null ? RecipeDraft.empty() : null;
    _recipe = null;
    _errors = const {};
    _formError = null;
  }

  String get _separator => nutritionNumber(context).symbols.DECIMAL_SEP;

  // -------------------------------------------------------- unsaved changes

  bool get _changed {
    final draft = _draft;
    final loaded = _loaded;
    return draft != null && loaded != null && !draft.sameContentAs(loaded);
  }

  /// Reports [_changed] to [unsavedChangesProvider] (and so to the leave
  /// guard) after this frame; a provider cannot change during build.
  void _reportChanges() {
    if (_changed == ref.read(unsavedChangesProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _changed != ref.read(unsavedChangesProvider)) {
        _unsaved.set(_changed);
      }
    });
  }

  // ---------------------------------------------------------------- editing

  /// Applies [op] to the draft and drops the errors it makes stale: the
  /// error of [field], or every ingredient error when the list changed
  /// (their paths are positions at the time of sending).
  void _edit(RecipeDraft Function(RecipeDraft) op, {String? field}) {
    final draft = _draft;
    if (draft == null || _saving) return;
    setState(() {
      _draft = op(draft);
      _errors = {
        for (final MapEntry(:key, :value) in _errors.entries)
          if (field == null ? !key.startsWith('ingredients') : key != field)
            key: value,
      };
    });
  }

  Future<void> _addIngredient() async {
    final food = await showFoodPickerSheet(context);
    if (food == null || !mounted) return;
    _edit((d) => d.addIngredient(IngredientDraft.fromFood(food)));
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
    final id = widget.id;
    try {
      final repo = ref.read(recipesRepositoryProvider);
      final saved = id == null
          ? await repo.create(body)
          : await repo.update(id, body);
      if (!mounted) return;
      ref.invalidate(recipeListProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.recipeSaved)));
      if (id == null) {
        // Leaving on purpose: the route's `onExit` must not ask.
        _loaded = _draft;
        _unsaved.set(false);
        context.go(Routes.coachRecipe(saved.id));
        return;
      }
      final reloaded = RecipeDraft.fromRecipe(
        saved,
        decimalSeparator: separator,
      );
      setState(() {
        _recipe = saved;
        _draft = _loaded = reloaded;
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

  /// Field errors go under their field or row; the rest (and errors without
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

  bool _isShownPath(RecipeDraft d, String path) {
    if (_fieldPaths.contains(path)) return true;
    final m = _ingredientPath.firstMatch(path);
    return m != null &&
        int.parse(m[1]!) < d.ingredients.length &&
        const {'foodId', 'quantityG', 'portionCount'}.contains(m[2]);
  }

  String? _fieldError(AppLocalizations l, String path) {
    final code = _errors[path];
    if (code == null) return null;
    if (path == 'ingredients' && code == 'REQUIRED') {
      return l.recipeNoIngredients;
    }
    return fieldErrorMessage(l, code);
  }

  List<String> _rowErrors(AppLocalizations l, int index) => [
    for (final field in const ['foodId', 'quantityG', 'portionCount'])
      ?_fieldError(l, 'ingredients[$index].$field'),
  ];

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final id = widget.id;
    AsyncValue<Recipe>? result;
    if (id != null) {
      final r = ref.watch(recipeProvider(id));
      result = r;
      final recipe = r.value;
      // First load only; a save refreshes the draft itself.
      if (_draft == null && recipe != null) {
        _recipe = recipe;
        _draft = _loaded = RecipeDraft.fromRecipe(
          recipe,
          decimalSeparator: _separator,
        );
      }
    }
    _reportChanges();
    final draft = _draft;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const NutritionTabs(location: Routes.coachRecipes),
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
                    else if (result != null &&
                        result.hasError &&
                        !result.isLoading)
                      _loadError(l, id!, result.error)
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

  Widget _header(AppLocalizations l, {required bool canSave}) => Row(
    children: [
      IconButton(
        tooltip: l.recipeBackToList,
        onPressed: () => context.go(Routes.coachRecipes),
        icon: const Icon(Icons.arrow_back),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          widget.id == null ? l.recipeNew : l.recipeEdit,
          maxLines: 1,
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

  Widget _loadError(AppLocalizations l, String id, Object? error) {
    final e = error is ApiError ? error : const ApiError(code: 'UNKNOWN');
    if (e.code == 'RECIPE_NOT_FOUND') {
      return ListMessage(
        icon: Icons.search_off,
        title: errorMessage(l, e),
        action: TextButton(
          onPressed: () => context.go(Routes.coachRecipes),
          child: Text(l.recipeBackToList),
        ),
      );
    }
    return ListMessage(
      icon: Icons.cloud_off_outlined,
      title: errorMessage(l, e),
      action: OutlinedButton(
        onPressed: () => ref.invalidate(recipeProvider(id)),
        child: Text(l.retry),
      ),
    );
  }

  Widget _text(
    AppLocalizations l,
    String path, {
    required String value,
    required String label,
    required ValueChanged<String> onChanged,
    TextInputType? keyboardType,
    int? minLines,
    int? maxLines = 1,
  }) => KeyedSubtree(
    key: ValueKey(path),
    child: DraftTextField(
      value: value,
      onChanged: onChanged,
      enabled: !_saving,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: minLines != null,
        errorText: _fieldError(l, path),
        errorMaxLines: 3,
      ),
    ),
  );

  List<Widget> _form(BuildContext context, AppLocalizations l, RecipeDraft d) {
    final theme = Theme.of(context);
    final formError = _formError;
    final listError = _fieldError(l, 'ingredients');
    final count = d.ingredients.length;
    final numbers = [
      _text(
        l,
        'servings',
        value: d.servingsText,
        label: l.recipeServings,
        keyboardType: TextInputType.number,
        onChanged: (v) =>
            _edit((d) => d.copyWith(servingsText: v), field: 'servings'),
      ),
      _text(
        l,
        'prepMinutes',
        value: d.prepText,
        label: l.recipePrepMinutes,
        keyboardType: TextInputType.number,
        onChanged: (v) =>
            _edit((d) => d.copyWith(prepText: v), field: 'prepMinutes'),
      ),
      _text(
        l,
        'cookMinutes',
        value: d.cookText,
        label: l.recipeCookMinutes,
        keyboardType: TextInputType.number,
        onChanged: (v) =>
            _edit((d) => d.copyWith(cookText: v), field: 'cookMinutes'),
      ),
    ];
    return [
      if (formError != null) ...[
        FormErrorBanner(formError),
        const SizedBox(height: 16),
      ],
      _text(
        l,
        'title',
        value: d.title,
        label: l.recipeTitle,
        onChanged: (v) => _edit((d) => d.copyWith(title: v), field: 'title'),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, c) => c.maxWidth < _narrowFields
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: numbers,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [for (final f in numbers) Expanded(child: f)],
              ),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.recipeSharedSwitch),
        value: d.shared,
        onChanged: _saving
            ? null
            : (v) => _edit((d) => d.copyWith(shared: v), field: 'visibility'),
      ),
      const SizedBox(height: 8),
      _text(
        l,
        'description',
        value: d.description,
        label: l.recipeDescription,
        minLines: 2,
        maxLines: 6,
        keyboardType: TextInputType.multiline,
        onChanged: (v) =>
            _edit((d) => d.copyWith(description: v), field: 'description'),
      ),
      const SizedBox(height: 16),
      _text(
        l,
        'instructions',
        value: d.instructions,
        label: l.recipeInstructions,
        minLines: 4,
        maxLines: 12,
        keyboardType: TextInputType.multiline,
        onChanged: (v) =>
            _edit((d) => d.copyWith(instructions: v), field: 'instructions'),
      ),
      const SizedBox(height: 24),
      Text(
        l.recipeIngredients,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      if (listError != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            listError,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      for (var i = 0; i < count; i++) ...[
        const SizedBox(height: 8),
        IngredientRow(
          key: ValueKey(d.ingredients[i].key),
          ingredient: d.ingredients[i],
          enabled: !_saving,
          errors: _rowErrors(l, i),
          onAmountChanged: (v) =>
              _edit((d) => d.updateIngredient(i, (x) => x.withAmount(v))),
          onUnitChanged: (p) =>
              _edit((d) => d.updateIngredient(i, (x) => x.withPortions(p))),
          onRemove: () => _edit((d) => d.removeIngredient(i)),
          onMoveUp: i == 0
              ? null
              : () => _edit((d) => d.moveIngredient(i, i - 1)),
          onMoveDown: i == count - 1
              ? null
              : () => _edit((d) => d.moveIngredient(i, i + 1)),
        ),
      ],
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _saving || count >= maxRecipeIngredients
              ? null
              : _addIngredient,
          icon: const Icon(Icons.add),
          label: Text(l.recipeAddIngredient),
        ),
      ),
      const SizedBox(height: 24),
      _perServing(context, l),
    ];
  }

  Widget _perServing(BuildContext context, AppLocalizations l) {
    final n = nutritionNumber(context);
    final recipe = _recipe;
    const muted = TextStyle(color: AppTokens.textMuted);
    return Container(
      key: const ValueKey('per-serving'),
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
            l.recipePerServing,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (recipe == null || _changed)
            Text(l.recipeTotalsOnSave, style: muted)
          else ...[
            Text('${n.format(recipe.kcal)} kcal'),
            Text(
              macroLine(
                l,
                n,
                protein: recipe.proteinG.toDouble(),
                carbs: recipe.carbsG.toDouble(),
                fat: recipe.fatG.toDouble(),
                fibre: recipe.fibreG.toDouble(),
              ),
              style: muted,
            ),
          ],
        ],
      ),
    );
  }
}
