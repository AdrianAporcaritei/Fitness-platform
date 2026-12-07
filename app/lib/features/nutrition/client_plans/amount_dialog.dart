import 'package:flutter/material.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/util/decimal.dart';
import '../foods/food_amount_input.dart';
import '../foods/nutrition_format.dart';
import '../recipes/recipe_draft.dart';

/// Asks for the amount of a food: [initialPortionCount] or [initialQuantityG]
/// when given, else 1 portion when the food has one, else 100 g. Returns
/// exactly one of grams or portions, or null when cancelled. [confirmLabel]
/// replaces "Add".
Future<({double? quantityG, double? portionCount})?> showFoodAmountDialog(
  BuildContext context, {
  required String foodName,
  String? portionName,
  double? portionG,
  num? initialQuantityG,
  num? initialPortionCount,
  String? confirmLabel,
}) => showDialog<({double? quantityG, double? portionCount})>(
  context: context,
  builder: (_) => _FoodAmountDialog(
    foodName: foodName,
    portionName: portionName,
    portionG: portionG,
    initialQuantityG: initialQuantityG,
    initialPortionCount: initialPortionCount,
    confirmLabel: confirmLabel,
  ),
);

class _FoodAmountDialog extends StatefulWidget {
  const _FoodAmountDialog({
    required this.foodName,
    this.portionName,
    this.portionG,
    this.initialQuantityG,
    this.initialPortionCount,
    this.confirmLabel,
  });

  final String foodName;
  final String? portionName;
  final double? portionG;
  final num? initialQuantityG;
  final num? initialPortionCount;
  final String? confirmLabel;

  @override
  State<_FoodAmountDialog> createState() => _FoodAmountDialogState();
}

class _FoodAmountDialogState extends State<_FoodAmountDialog> {
  late final bool _hasPortion =
      widget.portionName != null && widget.portionG != null;
  late var _inPortions =
      _hasPortion &&
      (widget.initialQuantityG == null || widget.initialPortionCount != null);
  late var _text = _initialText();
  String? _error;

  String _initialText() {
    final separator = nutritionNumber(context).symbols.DECIMAL_SEP;
    final initial = _inPortions
        ? widget.initialPortionCount
        : widget.initialQuantityG;
    if (initial != null) return amountToText(initial, separator);
    return _inPortions ? '1' : '100';
  }

  void _submit() {
    final l = AppLocalizations.of(context);
    final errors = <String, String>{};
    final amount = parseFoodAmount(
      amountText: _text,
      inPortions: _inPortions,
      portionG: widget.portionG,
      path: 'amount',
      errors: errors,
    );
    if (amount == null) {
      setState(() => _error = fieldErrorMessage(l, errors.values.first));
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.mealSheetAmountTitle(widget.foodName)),
      // A fixed width: AlertDialog measures intrinsic sizes, which a
      // SegmentedButton can't answer.
      content: SizedBox(
        width: 400,
        child: FoodAmountInput(
          amountText: _text,
          inPortions: _inPortions,
          portionName: widget.portionName,
          portionG: widget.portionG,
          errorText: _error,
          onAmountChanged: (v) => setState(() {
            _text = v;
            _error = null;
          }),
          onUnitChanged: (v) => setState(() {
            _inPortions = v;
            _error = null;
          }),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel ?? l.mealSheetAdd),
        ),
      ],
    );
  }
}

/// Asks for a number of servings (prefilled with [initial], else 1). Returns
/// it rounded to 2 decimals, or null when cancelled. [confirmLabel] replaces
/// "Add".
Future<double?> showServingsDialog(
  BuildContext context, {
  num? initial,
  String? confirmLabel,
}) => showDialog<double>(
  context: context,
  builder: (_) => _ServingsDialog(initial: initial, confirmLabel: confirmLabel),
);

class _ServingsDialog extends StatefulWidget {
  const _ServingsDialog({this.initial, this.confirmLabel});

  final num? initial;
  final String? confirmLabel;

  @override
  State<_ServingsDialog> createState() => _ServingsDialogState();
}

class _ServingsDialogState extends State<_ServingsDialog> {
  late final _controller = TextEditingController(
    text: amountToText(
      widget.initial ?? 1,
      nutritionNumber(context).symbols.DECIMAL_SEP,
    ),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final l = AppLocalizations.of(context);
    final text = _controller.text.trim();
    final value = parseDecimal(text);
    final servings = value == null ? null : roundTo(value, 2);
    if (text.isEmpty || servings == null || servings < 0.25 || servings > 20) {
      setState(
        () => _error = fieldErrorMessage(
          l,
          text.isEmpty ? 'REQUIRED' : 'OUT_OF_RANGE',
        ),
      );
      return;
    }
    Navigator.of(context).pop(servings);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.recipeServings),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(errorText: _error),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel ?? l.mealSheetAdd),
        ),
      ],
    );
  }
}
