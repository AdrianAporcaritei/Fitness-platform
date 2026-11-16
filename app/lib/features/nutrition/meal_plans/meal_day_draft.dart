import 'package:flutter/foundation.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/util/decimal.dart';
import '../recipes/recipe_draft.dart';

/// Most meals a day can hold.
const maxMealsPerDay = 8;

/// Most items a meal can hold.
const maxItemsPerMeal = 30;

const _maxNotes = 2000;
const _maxMealName = 60;
final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// The order new meals take their type in.
const _typeOrder = [
  MealType.breakfast,
  MealType.lunch,
  MealType.dinner,
  MealType.snack,
];

var _nextKey = 0;

/// One item of a meal as edited: a food (grams or portions) or a recipe
/// (servings), with the amount as typed.
@immutable
class MealItemDraft {
  MealItemDraft({
    String? key,
    required this.kind,
    this.foodId,
    this.foodName = '',
    this.foodOwner = FoodOwner.own,
    this.foodDeleted = false,
    this.portionName,
    this.portionG,
    this.amountText = '',
    this.inPortions = false,
    this.recipeId,
    this.recipeTitle = '',
    this.recipeDeleted = false,
    this.servingsText = '',
    this.saved,
  }) : key = key ?? 'item-${_nextKey++}';

  /// A new food item: 1 portion when the food has one, else 100 g.
  factory MealItemDraft.fromFood(Food food) {
    final portion = food.portionName != null && food.portionG != null;
    return MealItemDraft(
      kind: MealItemKind.food,
      foodId: food.id,
      foodName: food.name,
      foodOwner: food.owner,
      portionName: food.portionName,
      portionG: food.portionG?.toDouble(),
      amountText: portion ? '1' : '100',
      inPortions: portion,
    );
  }

  /// A new recipe item: 1 serving.
  factory MealItemDraft.fromRecipe(RecipeSummary recipe) => MealItemDraft(
    kind: MealItemKind.recipe,
    recipeId: recipe.id,
    recipeTitle: recipe.title,
    servingsText: '1',
  );

  /// A saved item. [decimalSeparator] writes its amount for the UI language.
  factory MealItemDraft.fromItem(MealItem i, {String decimalSeparator = '.'}) {
    if (i.kind == MealItemKind.recipe) {
      return MealItemDraft(
        kind: MealItemKind.recipe,
        recipeId: i.recipeId,
        recipeTitle: i.recipeTitle ?? '',
        recipeDeleted: i.recipeDeleted ?? false,
        servingsText: amountToText(i.servings ?? 1, decimalSeparator),
        saved: i,
      );
    }
    // A food that lost its portion since the save starts in grams.
    final count = _savedInPortions(i) ? i.portionCount : null;
    return MealItemDraft(
      kind: MealItemKind.food,
      foodId: i.foodId,
      foodName: i.foodName ?? '',
      foodOwner: i.foodOwner ?? FoodOwner.own,
      foodDeleted: i.foodDeleted ?? false,
      portionName: i.portionName,
      portionG: i.portionG?.toDouble(),
      amountText: amountToText(count ?? i.quantityG ?? 0, decimalSeparator),
      inPortions: count != null,
      saved: i,
    );
  }

  /// Local identity, kept when items move (not sent to the server).
  final String key;
  final MealItemKind kind;

  final String? foodId;
  final String foodName;
  final FoodOwner foodOwner;
  final bool foodDeleted;
  final String? portionName;
  final double? portionG;
  final String amountText;

  /// The amount counts the food's portions, not grams.
  final bool inPortions;

  final String? recipeId;
  final String recipeTitle;
  final bool recipeDeleted;
  final String servingsText;

  /// The item as last loaded or saved (its server values), if any.
  final MealItem? saved;

  bool get isRecipe => kind == MealItemKind.recipe;

  bool get hasPortion => portionName != null && portionG != null;

  /// The saved values still describe this item: it has not been edited.
  bool get showsSaved {
    final s = saved;
    if (s == null) return false;
    if (isRecipe) {
      final servings = parseDecimal(servingsText);
      return servings != null && servings == s.servings;
    }
    final savedPortions = _savedInPortions(s);
    if (inPortions != savedPortions) return false;
    final amount = parseDecimal(amountText);
    return amount != null &&
        amount == (savedPortions ? s.portionCount : s.quantityG);
  }

  /// The saved item counts portions and its food still has one.
  static bool _savedInPortions(MealItem i) =>
      i.portionCount != null && i.portionName != null && i.portionG != null;

  MealItemDraft withAmount(String text) => _copy(amountText: text);

  /// Switches the unit; the typed text stays as it is.
  MealItemDraft withPortions(bool portions) => _copy(inPortions: portions);

  MealItemDraft withServings(String text) => _copy(servingsText: text);

  MealItemDraft _copy({
    String? amountText,
    bool? inPortions,
    String? servingsText,
  }) => MealItemDraft(
    key: key,
    kind: kind,
    foodId: foodId,
    foodName: foodName,
    foodOwner: foodOwner,
    foodDeleted: foodDeleted,
    portionName: portionName,
    portionG: portionG,
    amountText: amountText ?? this.amountText,
    inPortions: inPortions ?? this.inPortions,
    recipeId: recipeId,
    recipeTitle: recipeTitle,
    recipeDeleted: recipeDeleted,
    servingsText: servingsText ?? this.servingsText,
    saved: saved,
  );

  bool _sameContentAs(MealItemDraft o) =>
      kind == o.kind &&
      foodId == o.foodId &&
      recipeId == o.recipeId &&
      amountText == o.amountText &&
      inPortions == o.inPortions &&
      servingsText == o.servingsText;

  MealItemRequest? _toRequest(String path, Map<String, String> errors) {
    if (isRecipe) {
      final text = servingsText.trim();
      final field = '$path.servings';
      if (text.isEmpty) {
        errors[field] = 'REQUIRED';
        return null;
      }
      final value = parseDecimal(text);
      final servings = value == null ? null : roundTo(value, 2);
      if (servings == null || servings < 0.25 || servings > 20) {
        errors[field] = 'OUT_OF_RANGE';
        return null;
      }
      return MealItemRequest(
        kind: MealItemKind.recipe,
        recipeId: recipeId,
        servings: servings,
      );
    }
    final amount = parseFoodAmount(
      amountText: amountText,
      inPortions: inPortions,
      portionG: portionG,
      path: path,
      errors: errors,
    );
    if (amount == null) return null;
    return MealItemRequest(
      kind: MealItemKind.food,
      foodId: foodId,
      quantityG: amount.quantityG,
      portionCount: amount.portionCount,
    );
  }
}

/// One meal as edited.
@immutable
class MealDraft {
  MealDraft({
    String? key,
    required this.type,
    required this.name,
    required this.time,
    required this.items,
  }) : key = key ?? 'meal-${_nextKey++}';

  factory MealDraft.fromMeal(Meal m, {String decimalSeparator = '.'}) {
    final time = m.timeOfDay ?? '';
    return MealDraft(
      type: m.mealType,
      name: m.name ?? '',
      // The server may answer HH:mm:ss.
      time: time.length >= 5 ? time.substring(0, 5) : time,
      items: [
        for (final i in m.items)
          MealItemDraft.fromItem(i, decimalSeparator: decimalSeparator),
      ],
    );
  }

  /// Local identity, kept when meals move (not sent to the server).
  final String key;
  final MealType type;
  final String name;

  /// `HH:mm`, or empty for no time.
  final String time;
  final List<MealItemDraft> items;

  MealDraft copyWith({
    MealType? type,
    String? name,
    String? time,
    List<MealItemDraft>? items,
  }) => MealDraft(
    key: key,
    type: type ?? this.type,
    name: name ?? this.name,
    time: time ?? this.time,
    items: items ?? this.items,
  );

  /// Whether [time] is empty or a valid `HH:mm`.
  bool get timeIsValid =>
      time.trim().isEmpty || _timePattern.hasMatch(time.trim());

  MealDraft addItem(MealItemDraft i) => copyWith(items: [...items, i]);

  MealDraft removeItem(int index) =>
      copyWith(items: [...items]..removeAt(index));

  MealDraft moveItem(int from, int to) {
    final list = [...items];
    list.insert(to, list.removeAt(from));
    return copyWith(items: list);
  }

  MealDraft updateItem(int index, MealItemDraft Function(MealItemDraft) op) =>
      copyWith(items: [...items]..[index] = op(items[index]));

  bool _sameContentAs(MealDraft o) {
    if (type != o.type ||
        name != o.name ||
        time != o.time ||
        items.length != o.items.length) {
      return false;
    }
    for (var i = 0; i < items.length; i++) {
      if (!items[i]._sameContentAs(o.items[i])) return false;
    }
    return true;
  }
}

/// The day editor's state: every field as typed.
@immutable
class MealDayDraft {
  const MealDayDraft({required this.notes, required this.meals});

  factory MealDayDraft.fromDay(
    MealPlanDay d, {
    String decimalSeparator = '.',
  }) => MealDayDraft(
    notes: d.notes ?? '',
    meals: [
      for (final m in d.meals)
        MealDraft.fromMeal(m, decimalSeparator: decimalSeparator),
    ],
  );

  final String notes;
  final List<MealDraft> meals;

  MealDayDraft copyWith({String? notes, List<MealDraft>? meals}) =>
      MealDayDraft(notes: notes ?? this.notes, meals: meals ?? this.meals);

  /// The type a new meal gets: the one after the last meal's type in
  /// Breakfast, Lunch, Dinner, Snack (and Breakfast after Snack).
  MealType get nextMealType {
    if (meals.isEmpty) return MealType.breakfast;
    final i = _typeOrder.indexOf(meals.last.type);
    return _typeOrder[(i + 1) % _typeOrder.length];
  }

  MealDayDraft addMeal() => copyWith(
    meals: [
      ...meals,
      MealDraft(type: nextMealType, name: '', time: '', items: const []),
    ],
  );

  MealDayDraft removeMeal(int index) =>
      copyWith(meals: [...meals]..removeAt(index));

  MealDayDraft moveMeal(int from, int to) {
    final list = [...meals];
    list.insert(to, list.removeAt(from));
    return copyWith(meals: list);
  }

  MealDayDraft updateMeal(int index, MealDraft Function(MealDraft) op) =>
      copyWith(meals: [...meals]..[index] = op(meals[index]));

  /// The same values as [o] (keys and server values are ignored).
  bool sameContentAs(MealDayDraft o) {
    if (notes != o.notes || meals.length != o.meals.length) return false;
    for (var i = 0; i < meals.length; i++) {
      if (!meals[i]._sameContentAs(o.meals[i])) return false;
    }
    return true;
  }

  /// The request for this draft, or null when a value is out of the server's
  /// rules; then [errorsOut] gets field path (server paths) to error code.
  MealPlanDayRequest? toRequest(Map<String, String> errorsOut) {
    final errors = <String, String>{};
    final n = notes.trim();
    if (n.length > _maxNotes) errors['notes'] = 'TOO_LONG';
    if (meals.length > maxMealsPerDay) errors['meals'] = 'TOO_MANY';
    final requests = <MealRequest>[];
    for (var m = 0; m < meals.length; m++) {
      final meal = meals[m];
      final path = 'meals[$m]';
      final name = meal.name.trim();
      if (name.length > _maxMealName) errors['$path.name'] = 'TOO_LONG';
      if (!meal.timeIsValid) errors['$path.timeOfDay'] = 'INVALID';
      if (meal.items.length > maxItemsPerMeal) {
        errors['$path.items'] = 'TOO_MANY';
      }
      final items = <MealItemRequest>[];
      for (var k = 0; k < meal.items.length; k++) {
        final item = meal.items[k]._toRequest('$path.items[$k]', errors);
        if (item != null) items.add(item);
      }
      final time = meal.time.trim();
      requests.add(
        MealRequest(
          mealType: meal.type,
          name: name.isEmpty ? null : name,
          timeOfDay: time.isEmpty ? null : time,
          items: items,
        ),
      );
    }
    if (errors.isNotEmpty) {
      errorsOut.addAll(errors);
      return null;
    }
    return MealPlanDayRequest(meals: requests, notes: n.isEmpty ? null : n);
  }
}
