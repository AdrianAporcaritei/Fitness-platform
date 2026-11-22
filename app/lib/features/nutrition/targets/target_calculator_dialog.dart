import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/util/decimal.dart';
import '../../client_profile/profile_labels.dart';
import '../foods/nutrition_format.dart';
import 'manual_target_dialog.dart';
import 'nutrition_targets_repository.dart';

/// Below this width the dialog fills the screen.
const _fullScreenBelow = 700.0;

/// The preview runs this long after the last parameter change.
const _debounce = Duration(milliseconds: 400);

/// Missing-data answers (409) that replace the result.
const _profileCodes = {'PROFILE_REQUIRED', 'BODY_FAT_REQUIRED'};
const _weightCode = 'WEIGHT_REQUIRED';

/// Opens the target calculator for [clientId]; true when a target was saved
/// (the caller reloads what shows it).
Future<bool> showTargetCalculatorDialog(
  BuildContext context,
  String clientId,
) async {
  final fullScreen = MediaQuery.sizeOf(context).width < _fullScreenBelow;
  final body = TargetCalculatorDialog(clientId: clientId);
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => fullScreen
            ? Dialog.fullscreen(child: body)
            : Dialog(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 560,
                    maxHeight: 900,
                  ),
                  child: body,
                ),
              ),
      ) ??
      false;
}

class TargetCalculatorDialog extends ConsumerStatefulWidget {
  const TargetCalculatorDialog({super.key, required this.clientId});

  final String clientId;

  @override
  ConsumerState<TargetCalculatorDialog> createState() =>
      _TargetCalculatorDialogState();
}

class _TargetCalculatorDialogState
    extends ConsumerState<TargetCalculatorDialog> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final NutritionTargetsRepository _repo = ref.read(
    nutritionTargetsRepositoryProvider,
  );
  final _adjustment = TextEditingController();
  final _proteinPerKg = TextEditingController();
  final _fatPerKg = TextEditingController();
  final _final = TargetFinalControllers();
  Timer? _timer;

  /// Numbers the requests; only the newest one's answer is shown.
  var _seq = 0;
  var _loading = true;
  NutritionCalculation? _result;

  /// A 409 missing-data answer; it replaces the result.
  ApiError? _missing;

  /// Any other failure of the newest preview; Save waits for a success.
  Object? _previewError;

  /// The parameter fields got the server's values from a first success.
  var _prefilled = false;

  /// The coach typed a final number: new results no longer overwrite them.
  var _manual = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    // The body is required; empty asks for the server's defaults.
    _preview(const NutritionCalculationRequest());
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [_adjustment, _proteinPerKg, _fatPerKg]) {
      c.dispose();
    }
    _final.dispose();
    super.dispose();
  }

  // --- parameters ---------------------------------------------------------

  String? _adjustmentError(AppLocalizations l) {
    final t = _adjustment.text.trim();
    if (t.isEmpty) return null;
    final v = int.tryParse(t);
    if (v == null) return l.measurementInvalidNumber;
    return v < -40 || v > 40 ? fieldErrorMessage(l, 'OUT_OF_RANGE') : null;
  }

  String? _perKgError(AppLocalizations l, String text, num min, num max) {
    final t = text.trim();
    if (t.isEmpty) return null;
    final v = parseDecimal(t);
    if (v == null) return l.measurementInvalidNumber;
    return v < min || v > max || !hasOneDecimalAtMost(v)
        ? fieldErrorMessage(l, 'OUT_OF_RANGE')
        : null;
  }

  String? _proteinError(AppLocalizations l) =>
      _perKgError(l, _proteinPerKg.text, 0.5, 4.0);

  String? _fatError(AppLocalizations l) =>
      _perKgError(l, _fatPerKg.text, 0.3, 2.0);

  bool _paramsValid(AppLocalizations l) =>
      _adjustmentError(l) == null &&
      _proteinError(l) == null &&
      _fatError(l) == null;

  /// The typed parameters; an empty field lets the server use its default.
  NutritionCalculationRequest _paramsRequest() {
    num? decimal(TextEditingController c) =>
        c.text.trim().isEmpty ? null : parseDecimal(c.text);
    final pct = _adjustment.text.trim();
    return NutritionCalculationRequest(
      adjustmentPct: pct.isEmpty ? null : int.parse(pct),
      proteinGPerKg: decimal(_proteinPerKg),
      fatGPerKg: decimal(_fatPerKg),
    );
  }

  void _paramsChanged() {
    _timer?.cancel();
    final l = AppLocalizations.of(context);
    if (_paramsValid(l)) {
      _timer = Timer(_debounce, () => _preview(_paramsRequest()));
    }
    setState(() {});
  }

  // --- preview and save ---------------------------------------------------

  Future<void> _preview(NutritionCalculationRequest body) async {
    final seq = ++_seq;
    // The first one runs from initState, where _loading starts true.
    if (seq > 1) setState(() => _loading = true);
    try {
      final result = await _repo.preview(widget.clientId, body);
      if (!mounted || seq != _seq) return;
      setState(() {
        _loading = false;
        _result = result;
        _missing = null;
        _previewError = null;
        if (!_prefilled) _prefill(result.inputs);
        if (!_manual) _copyResult(result);
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      final missing =
          e is ApiError &&
          (_profileCodes.contains(e.code) || e.code == _weightCode);
      setState(() {
        _loading = false;
        if (missing) {
          _missing = e;
          _previewError = null;
          _result = null;
        } else {
          _previewError = e;
        }
      });
      if (!missing) _showError(e);
    }
  }

  /// The server's parameter values, into the fields the coach left empty.
  void _prefill(NutritionCalculationInputs inputs) {
    _prefilled = true;
    final number = targetFieldNumber(context);
    void fill(TextEditingController c, String text) {
      if (c.text.trim().isEmpty) c.text = text;
    }

    fill(_adjustment, '${inputs.adjustmentPct}');
    fill(_proteinPerKg, number.format(inputs.proteinGPerKg));
    fill(_fatPerKg, number.format(inputs.fatGPerKg));
  }

  void _copyResult(NutritionCalculation r) {
    final number = targetFieldNumber(context);
    _final.kcal.text = '${r.kcal}';
    _final.protein.text = number.format(r.proteinG);
    _final.carbs.text = number.format(r.carbsG);
    _final.fat.text = number.format(r.fatG);
  }

  void _resetToCalculated() {
    final result = _result;
    if (result == null) return;
    setState(() {
      _manual = false;
      _copyResult(result);
    });
  }

  void _showError(Object e) {
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(detailedErrorMessage(AppLocalizations.of(context), e)),
        ),
      );
  }

  bool _canSave(AppLocalizations l) =>
      !_saving &&
      !_loading &&
      !(_timer?.isActive ?? false) &&
      _result != null &&
      _missing == null &&
      _previewError == null &&
      _paramsValid(l) &&
      _final.valid(l);

  Future<void> _save() async {
    final result = _result;
    if (result == null || !_canSave(AppLocalizations.of(context))) return;
    setState(() => _saving = true);
    final inputs = result.inputs;
    try {
      await _repo.create(
        widget.clientId,
        _final.request(
          calculation: NutritionCalculationRequest(
            adjustmentPct: inputs.adjustmentPct,
            proteinGPerKg: inputs.proteinGPerKg,
            fatGPerKg: inputs.fatGPerKg,
          ),
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError(e);
    }
  }

  // --- layout -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final result = _result;
    final missing = _missing;
    final heading = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final VoidCallback? close = _saving
        ? null
        : () => Navigator.of(context).pop(false);

    Widget param(
      String key,
      TextEditingController controller,
      String label,
      String? error, {
      bool signed = false,
    }) => Expanded(
      child: TextField(
        key: Key(key),
        controller: controller,
        enabled: !_saving,
        keyboardType: TextInputType.numberWithOptions(
          decimal: !signed,
          signed: signed,
        ),
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 2,
        ),
        onChanged: (_) => _paramsChanged(),
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result != null) ...[
          _Inputs(calculation: result),
          const SizedBox(height: 16),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            param(
              'target-adjustment',
              _adjustment,
              l.nutritionTargetAdjustmentPct,
              _adjustmentError(l),
              signed: true,
            ),
            const SizedBox(width: 12),
            param(
              'target-protein-per-kg',
              _proteinPerKg,
              l.nutritionTargetProteinPerKg,
              _proteinError(l),
            ),
            const SizedBox(width: 12),
            param(
              'target-fat-per-kg',
              _fatPerKg,
              l.nutritionTargetFatPerKg,
              _fatError(l),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (missing != null)
          _MissingData(error: missing)
        else if (result != null)
          _Result(calculation: result)
        else if (_previewError != null && !_loading)
          _PreviewFailed(
            error: _previewError!,
            onRetry: () {
              _timer?.cancel();
              if (_paramsValid(l)) _preview(_paramsRequest());
            },
          )
        else if (_loading)
          const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 16),
        Text(l.nutritionTargetFinal, style: heading),
        const SizedBox(height: 8),
        Form(
          // Empty until the first result: no "required" errors before it.
          autovalidateMode: result == null && !_manual
              ? AutovalidateMode.disabled
              : AutovalidateMode.always,
          child: TargetFinalFields(
            controllers: _final,
            keyPrefix: 'target',
            enabled: !_saving,
            onChanged: () => setState(() => _manual = true),
          ),
        ),
        if (_manual) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.nutritionTargetSavedAsManual,
                style: const TextStyle(color: AppTokens.textMuted),
              ),
              if (result != null)
                TextButton(
                  onPressed: _saving ? null : _resetToCalculated,
                  child: Text(l.nutritionTargetResetToCalculated),
                ),
            ],
          ),
        ],
      ],
    );

    return PopScope(
      canPop: !_saving,
      child: ScaffoldMessenger(
        key: _messenger,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            key: const Key('target-calculator'),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.nutritionTargetCalculatorTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: close,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(child: SingleChildScrollView(child: content)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: close, child: Text(l.cancel)),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const Key('target-save'),
                      onPressed: _canSave(l) ? _save : null,
                      child: Text(l.save),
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

/// The formula and the inputs the calculation used, with their dates.
class _Inputs extends StatelessWidget {
  const _Inputs({required this.calculation});

  final NutritionCalculation calculation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final date = DateFormat(
      'd MMM yyyy',
      Localizations.localeOf(context).toString(),
    );
    final inputs = calculation.inputs;
    final bodyFat = inputs.bodyFatPct;
    final bodyFatOn = inputs.bodyFatMeasuredOn;
    const muted = TextStyle(color: AppTokens.textMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.nutritionTargetFormula(bmrFormulaLabel(l, calculation.formula)),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l.nutritionTargetInputWeight(
            n.format(inputs.weightKg),
            date.format(inputs.weightMeasuredOn),
          ),
          style: muted,
        ),
        if (bodyFat != null)
          Text(
            l.nutritionTargetInputBodyFat(
              n.format(bodyFat),
              bodyFatOn == null ? '–' : date.format(bodyFatOn),
            ),
            style: muted,
          ),
        Text(
          l.nutritionTargetInputHeight(n.format(inputs.heightCm)),
          style: muted,
        ),
        Text(l.nutritionTargetInputAge(inputs.ageYears), style: muted),
        Text(l.nutritionTargetInputSex(sexLabel(l, inputs.sex)), style: muted),
        Text(
          l.nutritionTargetInputActivity(
            activityLevelLabel(l, inputs.activityLevel),
          ),
          style: muted,
        ),
      ],
    );
  }
}

/// BMR, TDEE, the adjustment and the calculated target.
class _Result extends StatelessWidget {
  const _Result({required this.calculation});

  final NutritionCalculation calculation;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final oneDecimal =
        NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
          ..turnOffGrouping()
          ..minimumFractionDigits = 1
          ..maximumFractionDigits = 1;
    final c = calculation;
    final adjustment = c.adjustmentKcal > 0
        ? '+${c.adjustmentKcal}'
        : '${c.adjustmentKcal}';
    Widget row(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: strong ? const TextStyle(fontWeight: FontWeight.w600) : null,
          ),
        ],
      ),
    );
    return Column(
      key: const Key('target-result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(l.nutritionTargetBmr, '${oneDecimal.format(c.bmr)} kcal'),
        row(l.nutritionTargetTdee, '${oneDecimal.format(c.tdee)} kcal'),
        row(l.nutritionTargetAdjustment, '$adjustment kcal'),
        row(
          l.nutritionTargetResult,
          l.nutritionTargetKcal(c.kcal),
          strong: true,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            l.nutritionTargetMacros(
              n.format(c.proteinG),
              n.format(c.carbsG),
              n.format(c.fatG),
            ),
            style: const TextStyle(color: AppTokens.textMuted),
          ),
        ),
      ],
    );
  }
}

/// A 409 answer: what is missing and where the coach fixes it.
class _MissingData extends StatelessWidget {
  const _MissingData({required this.error});

  final ApiError error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      key: const Key('target-missing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          errorMessage(l, error),
          style: const TextStyle(color: AppTokens.errorText),
        ),
        const SizedBox(height: 4),
        Text(
          _profileCodes.contains(error.code)
              ? l.nutritionTargetHintProfile
              : l.nutritionTargetHintProgress,
          style: const TextStyle(color: AppTokens.textMuted),
        ),
      ],
    );
  }
}

/// The opening preview failed for another reason than missing data.
class _PreviewFailed extends StatelessWidget {
  const _PreviewFailed({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detailedErrorMessage(l, error),
          style: const TextStyle(color: AppTokens.errorText),
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const Key('target-retry'),
          onPressed: onRetry,
          child: Text(l.retry),
        ),
      ],
    );
  }
}
