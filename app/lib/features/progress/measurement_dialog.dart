import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/util/decimal.dart';
import '../../core/widgets/form_error_banner.dart';
import '../client_profile/server_errors.dart';
import 'progress_labels.dart';
import 'progress_metrics.dart';
import 'progress_repository.dart';

const maxMeasurementNotesLength = 1000;

/// Add a measurement, or edit [existing] (a full replacement). True when it
/// was saved; the measurement lists are then reloaded.
Future<bool> showMeasurementDialog(
  BuildContext context, {
  required String clientId,
  Measurement? existing,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => MeasurementDialog(clientId: clientId, existing: existing),
  );
  return saved ?? false;
}

class MeasurementDialog extends ConsumerStatefulWidget {
  const MeasurementDialog({super.key, required this.clientId, this.existing});

  final String clientId;
  final Measurement? existing;

  @override
  ConsumerState<MeasurementDialog> createState() => _MeasurementDialogState();
}

class _MeasurementDialogState extends ConsumerState<MeasurementDialog> {
  /// The request field of each metric.
  static const _apiField = {
    ProgressMetric.weight: 'weightKg',
    ProgressMetric.bodyFat: 'bodyFatPct',
    ProgressMetric.fatMass: 'fatMassKg',
    ProgressMetric.musclePct: 'musclePct',
    ProgressMetric.muscleMass: 'muscleMassKg',
    ProgressMetric.waist: 'waistCm',
    ProgressMetric.hips: 'hipsCm',
    ProgressMetric.chest: 'chestCm',
    ProgressMetric.arm: 'armCm',
    ProgressMetric.thigh: 'thighCm',
  };

  static final _visibleFields = {..._apiField.values, 'measuredOn', 'notes'};

  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  final _values = {
    for (final m in ProgressMetric.values) m: TextEditingController(),
  };
  late final _notes = TextEditingController(text: widget.existing?.notes ?? '');
  late DateTime _today;
  late DateTime _date;
  bool _needValue = false;
  bool _submitting = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(nowProvider)();
    _today = DateTime(now.year, now.month, now.day);
    final on = widget.existing?.measuredOn;
    _date = on == null ? _today : DateTime(on.year, on.month, on.day);
  }

  /// Prefills the values in the user's locale ("72,4" in Romanian), without
  /// grouping so they parse back.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final existing = widget.existing;
    if (existing == null) return;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    )..turnOffGrouping();
    for (final MapEntry(key: metric, value: c) in _values.entries) {
      final v = metric.valueOf(existing);
      c.text = v == null ? '' : number.format(v);
    }
  }

  @override
  void dispose() {
    for (final c in _values.values) {
      c.dispose();
    }
    _notes.dispose();
    super.dispose();
  }

  double? _value(ProgressMetric m) => parseDecimal(_values[m]!.text);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      // An entry dated after the device's today (another time zone) stays
      // editable; new dates stop at today.
      lastDate: _date.isAfter(_today) ? _date : _today,
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _server.clearField('measuredOn');
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _server.clear();
      _needValue = false;
    });
    if (!_form.currentState!.validate()) return;
    if (ProgressMetric.values.every((m) => _value(m) == null)) {
      setState(() => _needValue = true);
      return;
    }
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    final notes = _notes.text.trim();
    final body = MeasurementRequest(
      measuredOn: _date,
      weightKg: _value(ProgressMetric.weight),
      bodyFatPct: _value(ProgressMetric.bodyFat),
      fatMassKg: _value(ProgressMetric.fatMass),
      musclePct: _value(ProgressMetric.musclePct),
      muscleMassKg: _value(ProgressMetric.muscleMass),
      waistCm: _value(ProgressMetric.waist),
      hipsCm: _value(ProgressMetric.hips),
      chestCm: _value(ProgressMetric.chest),
      armCm: _value(ProgressMetric.arm),
      thighCm: _value(ProgressMetric.thigh),
      notes: notes.isEmpty ? null : notes,
    );
    final repo = ref.read(progressRepositoryProvider);
    try {
      final existing = widget.existing;
      if (existing == null) {
        await repo.create(widget.clientId, body);
      } else {
        await repo.update(widget.clientId, existing.id, body);
      }
      if (!mounted) return;
      ref.invalidate(measurementsProvider);
      Navigator.of(context).pop(true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.fieldErrors.any((f) => f.field == 'values')) {
          _needValue = true;
        } else {
          _server.set(l, e, _visibleFields);
        }
      });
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

  Widget _numberField(AppLocalizations l, ProgressMetric metric, String label) {
    final field = _apiField[metric]!;
    return TextFormField(
      controller: _values[metric],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {
        _server.clearField(field);
        _needValue = false;
      }),
      validator: (text) {
        final t = text?.trim() ?? '';
        return t.isEmpty || parseDecimal(t) != null
            ? null
            : l.measurementInvalidNumber;
      },
      decoration: InputDecoration(
        labelText: label,
        errorText: _server.field(l, field),
        errorMaxLines: 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dateText = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(_date);
    final banner = _server.banner;
    const circumferences = [
      ProgressMetric.waist,
      ProgressMetric.hips,
      ProgressMetric.chest,
      ProgressMetric.arm,
      ProgressMetric.thigh,
    ];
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
                  widget.existing == null ? l.progressAdd : l.progressEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                if (banner != null) ...[
                  FormErrorBanner(banner),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  // A new key per date rebuilds the field with the new text.
                  key: ValueKey(dateText),
                  initialValue: dateText,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: InputDecoration(
                    labelText: l.measurementDate,
                    errorText: _server.field(l, 'measuredOn'),
                    errorMaxLines: 3,
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                _numberField(l, ProgressMetric.weight, l.measurementWeight),
                const SizedBox(height: 20),
                Text(
                  l.measurementBodyComposition,
                  style: const TextStyle(
                    color: AppTokens.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 16,
                  children: [
                    for (final (metric, label) in [
                      (ProgressMetric.bodyFat, l.measurementBodyFat),
                      (ProgressMetric.fatMass, l.measurementFatMass),
                      (ProgressMetric.musclePct, l.measurementMusclePct),
                      (ProgressMetric.muscleMass, l.measurementMuscleMass),
                    ])
                      SizedBox(
                        width: 200,
                        child: _numberField(l, metric, label),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  l.measurementCircumferences,
                  style: const TextStyle(
                    color: AppTokens.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 16,
                  children: [
                    for (final m in circumferences)
                      SizedBox(
                        width: 128,
                        child: _numberField(l, m, metricLabel(l, m)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  maxLength: maxMeasurementNotesLength,
                  minLines: 1,
                  maxLines: 4,
                  onChanged: (_) => setState(() => _server.clearField('notes')),
                  decoration: InputDecoration(
                    labelText: l.measurementNotes,
                    errorText: _server.field(l, 'notes'),
                    errorMaxLines: 3,
                  ),
                ),
                if (_needValue) ...[
                  const SizedBox(height: 8),
                  Text(
                    l.measurementNeedValue,
                    style: const TextStyle(color: AppTokens.errorText),
                  ),
                ],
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
