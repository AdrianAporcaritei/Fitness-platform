import 'package:flutter/foundation.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/util/decimal.dart';

/// Most ingredients a recipe can hold.
const maxRecipeIngredients = 50;

const _maxTitle = 120;
const _maxDescription = 2000;
const _maxInstructions = 5000;

var _nextKey = 0;

/// One ingredient as edited: the food, and its amount as typed, in grams or
/// in the food's portions.
@immutable
class IngredientDraft {
  IngredientDraft({
    String? key,
    required this.foodId,
    required this.foodName,
    required this.foodOwner,
    required this.portionName,
    required this.portionG,
    required this.amountText,
    required this.inPortions,
    this.foodDeleted = false,
    this.saved,
  }) : key = key ?? 'ingredient-${_nextKey++}';

  /// A new ingredient: 1 portion when the food has one, else 100 g.
  factory IngredientDraft.fromFood(Food food) {
    final portion = food.portionName != null && food.portionG != null;
    return IngredientDraft(
      foodId: food.id,
      foodName: food.name,
      foodOwner: food.owner,
      portionName: food.portionName,
      portionG: food.portionG?.toDouble(),
      amountText: portion ? '1' : '100',
      inPortions: portion,
    );
  }

  /// A saved ingredient, in portions when it was entered in portions.
  /// [decimalSeparator] writes the amount for the UI language ("12,5").
  factory IngredientDraft.fromIngredient(
    RecipeIngredient i, {
    String decimalSeparator = '.',
  }) {
    final count = i.portionCount;
    return IngredientDraft(
      foodId: i.foodId,
      foodName: i.foodName,
      foodOwner: i.foodOwner,
      foodDeleted: i.foodDeleted,
      portionName: i.portionName,
      portionG: i.portionG?.toDouble(),
      amountText: amountToText(count ?? i.quantityG, decimalSeparator),
      inPortions: count != null,
      saved: i,
    );
  }

  /// Local identity, kept when rows move (not sent to the server).
  final String key;
  final String foodId;
  final String foodName;
  final FoodOwner foodOwner;
  final bool foodDeleted;
  final String? portionName;
  final double? portionG;
  final String amountText;

  /// The amount counts the food's portions, not grams.
  final bool inPortions;

  /// The ingredient as last loaded or saved (its server values), if any.
  final RecipeIngredient? saved;

  bool get hasPortion => portionName != null && portionG != null;

  /// The saved values still describe this row: it has not been edited.
  bool get showsSaved {
    final s = saved;
    if (s == null || inPortions != (s.portionCount != null)) return false;
    final amount = parseDecimal(amountText);
    return amount != null && amount == (s.portionCount ?? s.quantityG);
  }

  IngredientDraft withAmount(String text) => _copy(amountText: text);

  /// Switches the unit; the typed text stays as it is.
  IngredientDraft withPortions(bool portions) => _copy(inPortions: portions);

  IngredientDraft _copy({String? amountText, bool? inPortions}) =>
      IngredientDraft(
        key: key,
        foodId: foodId,
        foodName: foodName,
        foodOwner: foodOwner,
        foodDeleted: foodDeleted,
        portionName: portionName,
        portionG: portionG,
        amountText: amountText ?? this.amountText,
        inPortions: inPortions ?? this.inPortions,
        saved: saved,
      );

  bool _sameContentAs(IngredientDraft o) =>
      foodId == o.foodId &&
      amountText == o.amountText &&
      inPortions == o.inPortions;
}

/// The recipe editor's state: every field as typed.
@immutable
class RecipeDraft {
  const RecipeDraft({
    required this.title,
    required this.servingsText,
    required this.prepText,
    required this.cookText,
    required this.description,
    required this.instructions,
    required this.shared,
    required this.ingredients,
  });

  /// A new recipe: 1 serving, private, no ingredients.
  factory RecipeDraft.empty() => const RecipeDraft(
    title: '',
    servingsText: '1',
    prepText: '',
    cookText: '',
    description: '',
    instructions: '',
    shared: false,
    ingredients: [],
  );

  factory RecipeDraft.fromRecipe(Recipe r, {String decimalSeparator = '.'}) =>
      RecipeDraft(
        title: r.title,
        servingsText: '${r.servings}',
        prepText: r.prepMinutes?.toString() ?? '',
        cookText: r.cookMinutes?.toString() ?? '',
        description: r.description ?? '',
        instructions: r.instructions ?? '',
        shared: r.visibility == RecipeVisibility.sharedWithClients,
        ingredients: [
          for (final i in r.ingredients)
            IngredientDraft.fromIngredient(
              i,
              decimalSeparator: decimalSeparator,
            ),
        ],
      );

  final String title;
  final String servingsText;
  final String prepText;
  final String cookText;
  final String description;
  final String instructions;
  final bool shared;
  final List<IngredientDraft> ingredients;

  RecipeDraft copyWith({
    String? title,
    String? servingsText,
    String? prepText,
    String? cookText,
    String? description,
    String? instructions,
    bool? shared,
    List<IngredientDraft>? ingredients,
  }) => RecipeDraft(
    title: title ?? this.title,
    servingsText: servingsText ?? this.servingsText,
    prepText: prepText ?? this.prepText,
    cookText: cookText ?? this.cookText,
    description: description ?? this.description,
    instructions: instructions ?? this.instructions,
    shared: shared ?? this.shared,
    ingredients: ingredients ?? this.ingredients,
  );

  RecipeDraft addIngredient(IngredientDraft i) =>
      copyWith(ingredients: [...ingredients, i]);

  RecipeDraft removeIngredient(int index) =>
      copyWith(ingredients: [...ingredients]..removeAt(index));

  /// Moves the ingredient at [from] to [to].
  RecipeDraft moveIngredient(int from, int to) {
    final list = [...ingredients];
    list.insert(to, list.removeAt(from));
    return copyWith(ingredients: list);
  }

  RecipeDraft updateIngredient(
    int index,
    IngredientDraft Function(IngredientDraft) op,
  ) =>
      copyWith(ingredients: [...ingredients]..[index] = op(ingredients[index]));

  /// The same values as [o] (row keys and server values are ignored).
  bool sameContentAs(RecipeDraft o) {
    if (title != o.title ||
        servingsText != o.servingsText ||
        prepText != o.prepText ||
        cookText != o.cookText ||
        description != o.description ||
        instructions != o.instructions ||
        shared != o.shared ||
        ingredients.length != o.ingredients.length) {
      return false;
    }
    for (var i = 0; i < ingredients.length; i++) {
      if (!ingredients[i]._sameContentAs(o.ingredients[i])) return false;
    }
    return true;
  }

  /// The request for this draft, or null when a value is out of the server's
  /// rules; then [errorsOut] gets field path (server paths) to error code.
  RecipeRequest? toRequest(Map<String, String> errorsOut) {
    final errors = <String, String>{};
    final t = title.trim();
    if (t.isEmpty) {
      errors['title'] = 'REQUIRED';
    } else if (t.length > _maxTitle) {
      errors['title'] = 'TOO_LONG';
    }
    final servings = _int(servingsText, 'servings', 1, 50, errors);
    final prep = _int(prepText, 'prepMinutes', 0, 1440, errors);
    final cook = _int(cookText, 'cookMinutes', 0, 1440, errors);
    if (servingsText.trim().isEmpty) errors['servings'] = 'REQUIRED';
    final desc = description.trim();
    if (desc.length > _maxDescription) errors['description'] = 'TOO_LONG';
    final instr = instructions.trim();
    if (instr.length > _maxInstructions) errors['instructions'] = 'TOO_LONG';
    if (ingredients.isEmpty) {
      errors['ingredients'] = 'REQUIRED';
    } else if (ingredients.length > maxRecipeIngredients) {
      errors['ingredients'] = 'TOO_MANY';
    }
    final items = <RecipeIngredientRequest>[];
    for (var i = 0; i < ingredients.length; i++) {
      final item = _ingredient(ingredients[i], 'ingredients[$i]', errors);
      if (item != null) items.add(item);
    }
    if (errors.isNotEmpty) {
      errorsOut.addAll(errors);
      return null;
    }
    return RecipeRequest(
      title: t,
      servings: servings!,
      prepMinutes: prep,
      cookMinutes: cook,
      description: desc.isEmpty ? null : desc,
      instructions: instr.isEmpty ? null : instr,
      visibility: shared
          ? RecipeVisibility.sharedWithClients
          : RecipeVisibility.private,
      ingredients: items,
    );
  }
}

/// An optional whole number in [min]..[max]; blank is null.
int? _int(
  String text,
  String path,
  int min,
  int max,
  Map<String, String> errors,
) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = int.tryParse(t);
  if (v == null || v < min || v > max) {
    errors[path] = 'OUT_OF_RANGE';
    return null;
  }
  return v;
}

/// Mirrors the server: grams 1–5000 (1 decimal), portions 0.25–50
/// (2 decimals) and at most 5000 g in all.
RecipeIngredientRequest? _ingredient(
  IngredientDraft d,
  String path,
  Map<String, String> errors,
) {
  final amount = parseFoodAmount(
    amountText: d.amountText,
    inPortions: d.inPortions,
    portionG: d.portionG,
    path: path,
    errors: errors,
  );
  if (amount == null) return null;
  return RecipeIngredientRequest(
    foodId: d.foodId,
    quantityG: amount.quantityG,
    portionCount: amount.portionCount,
  );
}

/// The amount of a food as typed, checked like the server does (see
/// [_ingredient]): exactly one of the two values is set. On a problem sets
/// the error code at `$path.quantityG` / `$path.portionCount` and returns
/// null.
({double? quantityG, double? portionCount})? parseFoodAmount({
  required String amountText,
  required bool inPortions,
  required double? portionG,
  required String path,
  required Map<String, String> errors,
}) {
  final field = inPortions ? '$path.portionCount' : '$path.quantityG';
  if (amountText.trim().isEmpty) {
    errors[field] = 'REQUIRED';
    return null;
  }
  final value = parseDecimal(amountText);
  if (inPortions) {
    if (portionG == null) {
      errors[field] = 'NO_PORTION';
      return null;
    }
    final count = value == null ? null : roundTo(value, 2);
    final grams = count == null ? null : roundTo(portionG * count, 1);
    if (count == null ||
        count < 0.25 ||
        count > 50 ||
        grams! < 1 ||
        grams > 5000) {
      errors[field] = 'OUT_OF_RANGE';
      return null;
    }
    return (quantityG: null, portionCount: count);
  }
  final grams = value == null ? null : roundTo(value, 1);
  if (grams == null || grams < 1 || grams > 5000) {
    errors[field] = 'OUT_OF_RANGE';
    return null;
  }
  return (quantityG: grams, portionCount: null);
}

/// [v] rounded half up to [decimals] (1 or 2) places.
double roundTo(double v, int decimals) {
  final f = decimals == 1 ? 10 : 100;
  return (v * f).round() / f;
}

/// "80", "12.5" or "1.25" (with [separator]).
String amountToText(num v, String separator) {
  final d = v.toDouble();
  final text = d == d.roundToDouble() ? '${d.round()}' : '$d';
  return text.replaceAll('.', separator);
}
