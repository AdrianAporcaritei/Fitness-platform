import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/util/decimal.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../client_profile/server_errors.dart';
import 'foods_repository.dart';

const _maxNameLength = 120;
const _maxPortionNameLength = 30;

/// Add a food, or edit [initial]. Returns the saved food, or null when the
/// dialog was cancelled. Callers reload their lists afterwards.
Future<Food?> showFoodFormDialog(BuildContext context, {Food? initial}) =>
    showDialog<Food>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FoodFormDialog(initial: initial),
    );

class FoodFormDialog extends ConsumerStatefulWidget {
  const FoodFormDialog({super.key, this.initial});

  final Food? initial;

  @override
  ConsumerState<FoodFormDialog> createState() => _FoodFormDialogState();
}

class _FoodFormDialogState extends ConsumerState<FoodFormDialog> {
  static const _visibleFields = {
    'name',
    'kcal100g',
    'protein100g',
    'carbs100g',
    'fat100g',
    'fibre100g',
    'portionName',
    'portionG',
  };

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _fibre = TextEditingController();
  final _portionName = TextEditingController();
  final _portionG = TextEditingController();
  bool _submitting = false;
  bool _prefilled = false;

  /// Prefills in the user's locale ("12,8" in Romanian), without grouping so
  /// the text parses back.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final food = widget.initial;
    if (food == null) return;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..turnOffGrouping();
    String text(num? v) => v == null ? '' : number.format(v);
    _name.text = food.name;
    _kcal.text = text(food.kcal100g);
    _protein.text = text(food.protein100g);
    _carbs.text = text(food.carbs100g);
    _fat.text = text(food.fat100g);
    _fibre.text = text(food.fibre100g);
    _portionName.text = food.portionName ?? '';
    _portionG.text = text(food.portionG);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _kcal,
      _protein,
      _carbs,
      _fat,
      _fibre,
      _portionName,
      _portionG,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Rounded to one decimal, as the server stores it.
  static double _round1(double v) => (v * 10).round() / 10;

  /// A number field: empty is "required" unless [required] is false; the
  /// value must lie within [min]..[max].
  String? _number(
    AppLocalizations l,
    String? text,
    double min,
    double max, {
    bool required = true,
  }) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) return required ? fieldErrorMessage(l, 'REQUIRED') : null;
    final v = parseDecimal(t);
    if (v == null) return l.measurementInvalidNumber;
    final r = _round1(v);
    return r < min || r > max ? fieldErrorMessage(l, 'OUT_OF_RANGE') : null;
  }

  String? _fatError(AppLocalizations l, String? text) {
    final own = _number(l, text, 0, 100);
    if (own != null) return own;
    final values = [_protein.text, _carbs.text, text ?? ''].map(parseDecimal);
    if (values.any((v) => v == null)) return null;
    final sum = values.fold<double>(0, (a, v) => a + _round1(v!));
    return sum > 100.0001 ? fieldErrorMessage(l, 'MACROS_OVER_100') : null;
  }

  String? _portionNameError(AppLocalizations l, String? text) {
    final t = text?.trim() ?? '';
    if (t.length > _maxPortionNameLength) {
      return fieldErrorMessage(l, 'TOO_LONG');
    }
    return t.isEmpty && _portionG.text.trim().isNotEmpty
        ? fieldErrorMessage(l, 'REQUIRED')
        : null;
  }

  String? _portionGramsError(AppLocalizations l, String? text) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) {
      return _portionName.text.trim().isNotEmpty
          ? fieldErrorMessage(l, 'REQUIRED')
          : null;
    }
    return _number(l, t, 1, 2000);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(_server.clear);
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    final portionName = _portionName.text.trim();
    final body = FoodRequest(
      name: _name.text.trim(),
      kcal100g: parseDecimal(_kcal.text)!,
      protein100g: parseDecimal(_protein.text)!,
      carbs100g: parseDecimal(_carbs.text)!,
      fat100g: parseDecimal(_fat.text)!,
      fibre100g: parseDecimal(_fibre.text),
      portionName: portionName.isEmpty ? null : portionName,
      portionG: parseDecimal(_portionG.text),
    );
    final repo = ref.read(foodsRepositoryProvider);
    try {
      final initial = widget.initial;
      final saved = initial == null
          ? await repo.create(body)
          : await repo.update(initial.id, body);
      if (!mounted) return;
      ref.invalidate(foodListProvider);
      Navigator.of(context).pop(saved);
    } on ApiError catch (e) {
      if (mounted) setState(() => _server.set(l, e, _visibleFields));
    } catch (_) {
      if (mounted) {
        setState(
          () => _server.set(l, const ApiError(code: 'UNKNOWN'), _visibleFields),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _field(
    AppLocalizations l,
    TextEditingController controller,
    String apiField,
    String label, {
    required FormFieldValidator<String> validator,
    bool decimal = true,
    int? maxLength,
    String? hint,
  }) => TextFormField(
    controller: controller,
    keyboardType: decimal
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    maxLength: maxLength,
    onChanged: (_) => setState(() => _server.clearField(apiField)),
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: maxLength == null ? null : '',
      errorText: _server.field(l, apiField),
      errorMaxLines: 3,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final banner = _server.banner;
    Widget half(Widget child) => SizedBox(width: 212, child: child);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.initial == null ? l.foodNew : l.foodEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  l.foodPer100g,
                  style: const TextStyle(color: AppTokens.textMuted),
                ),
                const SizedBox(height: 16),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                _field(
                  l,
                  _name,
                  'name',
                  l.foodName,
                  decimal: false,
                  validator: (text) {
                    final t = text?.trim() ?? '';
                    if (t.isEmpty) return fieldErrorMessage(l, 'REQUIRED');
                    return t.length > _maxNameLength
                        ? fieldErrorMessage(l, 'TOO_LONG')
                        : null;
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: [
                    half(
                      _field(
                        l,
                        _kcal,
                        'kcal100g',
                        l.foodKcal,
                        validator: (t) => _number(l, t, 0, 900),
                      ),
                    ),
                    half(
                      _field(
                        l,
                        _protein,
                        'protein100g',
                        l.foodProtein,
                        validator: (t) => _number(l, t, 0, 100),
                      ),
                    ),
                    half(
                      _field(
                        l,
                        _carbs,
                        'carbs100g',
                        l.foodCarbs,
                        validator: (t) => _number(l, t, 0, 100),
                      ),
                    ),
                    half(
                      _field(
                        l,
                        _fat,
                        'fat100g',
                        l.foodFat,
                        validator: (t) => _fatError(l, t),
                      ),
                    ),
                    half(
                      _field(
                        l,
                        _fibre,
                        'fibre100g',
                        l.foodFibre,
                        validator: (t) =>
                            _number(l, t, 0, 100, required: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: [
                    half(
                      _field(
                        l,
                        _portionName,
                        'portionName',
                        l.foodPortionName,
                        decimal: false,
                        hint: l.foodPortionHint,
                        validator: (t) => _portionNameError(l, t),
                      ),
                    ),
                    half(
                      _field(
                        l,
                        _portionG,
                        'portionG',
                        l.foodPortionGrams,
                        validator: (t) => _portionGramsError(l, t),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTokens.textMuted,
                      ),
                      child: Text(l.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
