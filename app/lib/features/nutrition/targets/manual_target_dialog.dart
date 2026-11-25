import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/util/decimal.dart';
import '../../../core/widgets/form_error_banner.dart';
import 'nutrition_targets_repository.dart';

const _minKcal = 800;
const _maxKcal = 6000;
const _maxGrams = 1000.0;

/// True when [v] has at most one decimal. The epsilon absorbs binary float
/// error (120.5 * 10 is exact, 0.3 * 10 is 3.0000000000000004).
bool hasOneDecimalAtMost(num v) => ((v * 10) - (v * 10).round()).abs() < 1e-6;

/// The localized error for a typed target kcal (a whole number 800–6000), or
/// null when it is valid.
String? targetKcalError(AppLocalizations l, String text) {
  final t = text.trim();
  if (t.isEmpty) return fieldErrorMessage(l, 'REQUIRED');
  final v = parseDecimal(t);
  if (v == null) return l.measurementInvalidNumber;
  return v != v.roundToDouble() || v < _minKcal || v > _maxKcal
      ? fieldErrorMessage(l, 'OUT_OF_RANGE')
      : null;
}

/// The localized error for typed macro grams (0–1000, one decimal at most),
/// or null when they are valid.
String? targetGramsError(AppLocalizations l, String text) {
  final t = text.trim();
  if (t.isEmpty) return fieldErrorMessage(l, 'REQUIRED');
  final v = parseDecimal(t);
  if (v == null) return l.measurementInvalidNumber;
  return v < 0 || v > _maxGrams || !hasOneDecimalAtMost(v)
      ? fieldErrorMessage(l, 'OUT_OF_RANGE')
      : null;
}

/// A number for a text field in the user's locale ("120,5" in Romanian),
/// 0-1 decimals and no grouping, so the text parses back.
NumberFormat targetFieldNumber(BuildContext context) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
      ..turnOffGrouping()
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;

/// The four final numbers of a target: kcal, protein, carbs and fat.
class TargetFinalControllers {
  final kcal = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();

  List<TextEditingController> get _all => [kcal, protein, carbs, fat];

  bool valid(AppLocalizations l) =>
      targetKcalError(l, kcal.text) == null &&
      [protein, carbs, fat].every((c) => targetGramsError(l, c.text) == null);

  /// The request for the typed values; call only when [valid].
  NutritionTargetRequest request({NutritionCalculationRequest? calculation}) =>
      NutritionTargetRequest(
        kcal: parseDecimal(kcal.text)!.round(),
        proteinG: parseDecimal(protein.text)!,
        carbsG: parseDecimal(carbs.text)!,
        fatG: parseDecimal(fat.text)!,
        calculation: calculation,
      );

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}

/// The four final number fields in two rows, keyed `<keyPrefix>-kcal`,
/// `-protein`, `-carbs` and `-fat`.
class TargetFinalFields extends StatelessWidget {
  const TargetFinalFields({
    super.key,
    required this.controllers,
    required this.keyPrefix,
    required this.enabled,
    this.onChanged,
  });

  final TargetFinalControllers controllers;
  final String keyPrefix;
  final bool enabled;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(
      String name,
      TextEditingController controller,
      String label,
      String? Function(AppLocalizations, String) error,
    ) => Expanded(
      child: TextFormField(
        key: Key('$keyPrefix-$name'),
        controller: controller,
        enabled: enabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, errorMaxLines: 2),
        validator: (text) => error(l, text ?? ''),
        onChanged: (_) => onChanged?.call(),
      ),
    );
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field(
              'kcal',
              controllers.kcal,
              l.nutritionTargetKcalField,
              targetKcalError,
            ),
            const SizedBox(width: 16),
            field(
              'protein',
              controllers.protein,
              l.foodProtein,
              targetGramsError,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field('carbs', controllers.carbs, l.foodCarbs, targetGramsError),
            const SizedBox(width: 16),
            field('fat', controllers.fat, l.foodFat, targetGramsError),
          ],
        ),
      ],
    );
  }
}

/// Opens the hand-typed target dialog for [clientId]; true when a target was
/// saved (the caller reloads what shows it).
Future<bool> showManualTargetDialog(
  BuildContext context,
  String clientId,
) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ManualTargetDialog(clientId: clientId),
    ) ??
    false;

class ManualTargetDialog extends ConsumerStatefulWidget {
  const ManualTargetDialog({super.key, required this.clientId});

  final String clientId;

  @override
  ConsumerState<ManualTargetDialog> createState() => _ManualTargetDialogState();
}

class _ManualTargetDialogState extends ConsumerState<ManualTargetDialog> {
  final _form = GlobalKey<FormState>();
  final _fields = TargetFinalControllers();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    try {
      await ref
          .read(nutritionTargetsRepositoryProvider)
          .create(widget.clientId, _fields.request());
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = detailedErrorMessage(l, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    return PopScope(
      canPop: !_saving,
      child: Dialog(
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
                    l.nutritionTargetManualTitle,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  if (error != null) ...[
                    FormErrorBanner(error),
                    const SizedBox(height: 16),
                  ],
                  TargetFinalFields(
                    controllers: _fields,
                    keyPrefix: 'manual',
                    enabled: !_saving,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: Text(l.cancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const Key('manual-save'),
                        onPressed: _saving ? null : _save,
                        child: Text(l.save),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
