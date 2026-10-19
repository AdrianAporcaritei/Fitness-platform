import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/widgets/form_error_banner.dart';
import 'client_profile_repository.dart';
import 'date_picker_form_field.dart';
import 'profile_form_dialog.dart' show parseDecimal;
import 'profile_labels.dart';
import 'server_errors.dart';

const maxGoalDescriptionLength = 200;
const maxGoalValue = 99999.99;

/// Add a goal, or edit [initial] (a full replacement).
class GoalFormDialog extends ConsumerStatefulWidget {
  const GoalFormDialog({super.key, required this.clientId, this.initial});

  final String clientId;
  final Goal? initial;

  /// True when the goal was saved.
  static Future<bool> show(
    BuildContext context, {
    required String clientId,
    Goal? initial,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GoalFormDialog(clientId: clientId, initial: initial),
    );
    return saved ?? false;
  }

  @override
  ConsumerState<GoalFormDialog> createState() => _GoalFormDialogState();
}

class _GoalFormDialogState extends ConsumerState<GoalFormDialog> {
  static const _visibleFields = {
    'type',
    'description',
    'startValue',
    'targetValue',
    'unit',
    'targetDate',
  };

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  late final _description = TextEditingController(
    text: widget.initial?.description ?? '',
  );
  final _start = TextEditingController();
  final _target = TextEditingController();
  late GoalType? _type = widget.initial?.type;
  late GoalUnit? _unit = widget.initial?.unit;
  late DateTime? _targetDate = widget.initial?.targetDate;
  bool _submitting = false;
  bool _prefilled = false;

  /// Prefills the values in the user's locale ("80,5" in Romanian), without
  /// grouping so they parse back.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..turnOffGrouping();
    String text(num? v) => v == null ? '' : number.format(v);
    _start.text = text(widget.initial?.startValue);
    _target.text = text(widget.initial?.targetValue);
  }

  @override
  void dispose() {
    _description.dispose();
    _start.dispose();
    _target.dispose();
    super.dispose();
  }

  /// Start and target values and the unit are all set or all empty.
  bool get _anyMeasure =>
      _start.text.trim().isNotEmpty ||
      _target.text.trim().isNotEmpty ||
      _unit != null;

  String? _validateValue(String? text) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) return _anyMeasure ? 'UNIT_INCOMPLETE' : null;
    final v = parseDecimal(t);
    return v == null || v <= 0 || v > maxGoalValue ? 'OUT_OF_RANGE' : null;
  }

  String? _validateDescription(String? text) =>
      _type == GoalType.custom && (text == null || text.trim().isEmpty)
      ? 'DESCRIPTION_REQUIRED'
      : null;

  FormFieldValidator<T> _localized<T>(
    AppLocalizations l,
    String? Function(T?) validator,
  ) => (value) {
    final code = validator(value);
    return code == null ? null : fieldErrorMessage(l, code);
  };

  Future<void> _submit() async {
    if (_submitting) return;
    setState(_server.clear);
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    final description = _description.text.trim();
    final body = SaveGoalRequest(
      type: _type!,
      description: description.isEmpty ? null : description,
      startValue: parseDecimal(_start.text),
      targetValue: parseDecimal(_target.text),
      unit: _unit,
      targetDate: _targetDate,
    );
    final repo = ref.read(clientProfileRepositoryProvider);
    try {
      final initial = widget.initial;
      if (initial == null) {
        await repo.createGoal(widget.clientId, body);
      } else {
        await repo.updateGoal(widget.clientId, initial.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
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

  Widget _valueField(
    AppLocalizations l, {
    required TextEditingController controller,
    required String label,
    required String field,
  }) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (_) => setState(() => _server.clearField(field)),
    validator: _localized(l, _validateValue),
    decoration: InputDecoration(
      labelText: label,
      errorText: _server.field(l, field),
      errorMaxLines: 3,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final current = _targetDate;
    final banner = _server.banner;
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
                  widget.initial == null
                      ? l.goalFormTitleAdd
                      : l.goalFormTitleEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                DropdownButtonFormField<GoalType>(
                  initialValue: _type,
                  isExpanded: true,
                  items: [
                    for (final v in GoalType.$valuesDefined)
                      DropdownMenuItem(
                        value: v,
                        child: Text(goalTypeLabel(l, v)),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _type = v;
                    _server.clearField('type');
                  }),
                  validator: _localized<GoalType>(
                    l,
                    (v) => v == null ? 'REQUIRED' : null,
                  ),
                  decoration: InputDecoration(
                    labelText: l.goalFieldType,
                    errorText: _server.field(l, 'type'),
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLength: maxGoalDescriptionLength,
                  onChanged: (_) =>
                      setState(() => _server.clearField('description')),
                  validator: _localized(l, _validateDescription),
                  decoration: InputDecoration(
                    labelText: l.goalFieldDescription,
                    errorText: _server.field(l, 'description'),
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 8),
                _valueField(
                  l,
                  controller: _start,
                  label: l.goalFieldStart,
                  field: 'startValue',
                ),
                const SizedBox(height: 16),
                _valueField(
                  l,
                  controller: _target,
                  label: l.goalFieldTarget,
                  field: 'targetValue',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<GoalUnit?>(
                  hint: Text(l.goalUnitNone),
                  initialValue: _unit,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<GoalUnit?>(
                      value: null,
                      child: Text(l.goalUnitNone),
                    ),
                    for (final v in GoalUnit.$valuesDefined)
                      DropdownMenuItem<GoalUnit?>(
                        value: v,
                        child: Text(goalUnitLabel(l, v)),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _unit = v;
                    _server.clearField('unit');
                  }),
                  validator: _localized<GoalUnit?>(
                    l,
                    (v) => v == null && _anyMeasure ? 'UNIT_INCOMPLETE' : null,
                  ),
                  decoration: InputDecoration(
                    labelText: l.goalFieldUnit,
                    errorText: _server.field(l, 'unit'),
                    errorMaxLines: 3,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
                const SizedBox(height: 16),
                DatePickerFormField(
                  label: l.goalFieldTargetDate,
                  value: current,
                  // An old target date can still be kept or cleared.
                  firstDate: current != null && current.isBefore(today)
                      ? current
                      : today,
                  lastDate: DateTime(now.year + 20, 12, 31),
                  initialPickerDate: today,
                  errorText: _server.field(l, 'targetDate'),
                  onChanged: (d) => setState(() {
                    _targetDate = d;
                    _server.clearField('targetDate');
                  }),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(false),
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
