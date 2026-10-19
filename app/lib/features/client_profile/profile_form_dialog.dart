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
import 'profile_labels.dart';
import 'server_errors.dart';

const minHeightCm = 100.0;
const maxHeightCm = 250.0;
const minAgeYears = 14;
const maxAgeYears = 100;

/// [now]'s date [years] years earlier; 29 February becomes 28 February in a
/// common year (as `LocalDate.minusYears` on the server).
DateTime _yearsBefore(DateTime now, int years) {
  final year = now.year - years;
  final lastDay = DateTime(year, now.month + 1, 0).day;
  return DateTime(year, now.month, now.day > lastDay ? lastDay : now.day);
}

/// Birth dates the server accepts (age 14-100): from today - 100 years to
/// today - 14 years, both included.
({DateTime earliest, DateTime latest}) birthDateBounds(DateTime now) => (
  earliest: _yearsBefore(now, maxAgeYears),
  latest: _yearsBefore(now, minAgeYears),
);

bool birthDateAccepted(DateTime birth, DateTime now) {
  final bounds = birthDateBounds(now);
  final day = DateTime(birth.year, birth.month, birth.day);
  return !day.isBefore(bounds.earliest) && !day.isAfter(bounds.latest);
}

/// "172.5" or "172,5" as a number; null when it is not one.
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// Create or edit a client's profile. The BMR formula is only offered when
/// [isCoach]; the dialog is the only place that sends it.
class ProfileFormDialog extends ConsumerStatefulWidget {
  const ProfileFormDialog({
    super.key,
    required this.clientId,
    required this.initial,
    required this.isCoach,
  });

  final String clientId;
  final ClientProfile? initial;
  final bool isCoach;

  /// True when the profile was saved.
  static Future<bool> show(
    BuildContext context, {
    required String clientId,
    ClientProfile? initial,
    required bool isCoach,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProfileFormDialog(
        clientId: clientId,
        initial: initial,
        isCoach: isCoach,
      ),
    );
    return saved ?? false;
  }

  @override
  ConsumerState<ProfileFormDialog> createState() => _ProfileFormDialogState();
}

class _ProfileFormDialogState extends ConsumerState<ProfileFormDialog> {
  final _form = GlobalKey<FormState>();
  final _server = ServerErrors();
  final _birthText = TextEditingController();
  final _height = TextEditingController();
  DateTime? _birthDate;
  Sex? _sex;
  ActivityLevel? _activity;
  DietaryPreference? _diet;
  late BmrFormula _formula =
      widget.initial?.bmrFormula ?? BmrFormula.mifflinStJeor;
  bool _submitting = false;
  bool _prefilled = false;

  Set<String> get _visibleFields => {
    'birthDate',
    'sex',
    'heightCm',
    'activityLevel',
    'dietaryPreference',
    if (widget.isCoach) 'bmrFormula',
  };

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p != null) {
      _birthDate = p.birthDate;
      _sex = p.sex;
      _activity = p.activityLevel;
      _diet = p.dietaryPreference;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final p = widget.initial;
    if (p != null) {
      _birthText.text = _formatDate(p.birthDate);
      _height.text = NumberFormat.decimalPattern(
        Localizations.localeOf(context).toString(),
      ).format(p.heightCm);
    }
  }

  @override
  void dispose() {
    _birthText.dispose();
    _height.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(d);

  Future<void> _pickDate() async {
    final now = ref.read(nowProvider)();
    final (:earliest, :latest) = birthDateBounds(now);
    var initial = _birthDate ?? DateTime(now.year - 30, now.month, now.day);
    if (initial.isAfter(latest)) initial = latest;
    if (initial.isBefore(earliest)) initial = earliest;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: earliest,
      lastDate: latest,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birthText.text = _formatDate(picked);
      _server.clearField('birthDate');
    });
  }

  String? _validateBirth(String? _) {
    final birth = _birthDate;
    if (birth == null) return 'REQUIRED';
    return birthDateAccepted(birth, ref.read(nowProvider)())
        ? null
        : 'OUT_OF_RANGE';
  }

  String? _validateHeight(String? text) {
    if (text == null || text.trim().isEmpty) return 'REQUIRED';
    final h = parseDecimal(text);
    return h == null || h < minHeightCm || h > maxHeightCm
        ? 'OUT_OF_RANGE'
        : null;
  }

  String? _required(Object? v) => v == null ? 'REQUIRED' : null;

  /// Wraps a validator so its error code is shown localized.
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
    try {
      await ref
          .read(clientProfileRepositoryProvider)
          .saveProfile(
            widget.clientId,
            SaveClientProfileRequest(
              birthDate: _birthDate!,
              sex: _sex!,
              heightCm: parseDecimal(_height.text)!,
              activityLevel: _activity!,
              dietaryPreference: _diet,
              bmrFormula: widget.isCoach ? _formula : null,
            ),
          );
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final formError = _server.banner;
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
                  widget.isCoach ? l.profileFormTitle : l.profileFormTitleOwn,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                if (formError != null) ...[
                  FormErrorBanner(formError),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _birthText,
                  readOnly: true,
                  onTap: _pickDate,
                  validator: _localized(l, _validateBirth),
                  decoration: InputDecoration(
                    labelText: l.profileBirthDate,
                    errorText: _server.field(l, 'birthDate'),
                    errorMaxLines: 3,
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                  ),
                ),
                const SizedBox(height: 16),
                _dropdown<Sex>(
                  label: l.profileSex,
                  value: _sex,
                  values: Sex.$valuesDefined,
                  text: (v) => sexLabel(l, v),
                  onChanged: (v) => setState(() => _sex = v),
                  field: 'sex',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _height,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) =>
                      setState(() => _server.clearField('heightCm')),
                  validator: _localized(l, _validateHeight),
                  decoration: InputDecoration(
                    labelText: l.profileHeight,
                    errorText: _server.field(l, 'heightCm'),
                    errorMaxLines: 3,
                  ),
                ),
                const SizedBox(height: 16),
                _dropdown<ActivityLevel>(
                  label: l.profileActivityLevel,
                  value: _activity,
                  values: ActivityLevel.$valuesDefined,
                  text: (v) => activityLevelLabel(l, v),
                  onChanged: (v) => setState(() => _activity = v),
                  field: 'activityLevel',
                ),
                const SizedBox(height: 16),
                _dropdown<DietaryPreference?>(
                  label: l.profileDiet,
                  value: _diet,
                  values: [null, ...DietaryPreference.$valuesDefined],
                  text: (v) => v == null ? l.profileDietNone : dietLabel(l, v),
                  onChanged: (v) => setState(() => _diet = v),
                  field: 'dietaryPreference',
                  required: false,
                ),
                if (widget.isCoach) ...[
                  const SizedBox(height: 16),
                  _dropdown<BmrFormula>(
                    label: l.profileBmrFormula,
                    value: _formula,
                    values: BmrFormula.$valuesDefined,
                    text: (v) => bmrFormulaLabel(l, v),
                    onChanged: (v) => setState(() => _formula = v ?? _formula),
                    field: 'bmrFormula',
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

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> values,
    required String Function(T) text,
    required ValueChanged<T?> onChanged,
    required String field,
    bool required = true,
  }) {
    final l = AppLocalizations.of(context);
    return DropdownButtonFormField<T>(
      // The optional field shows its "None" entry as the empty state.
      hint: required ? null : Text(text(null as T)),
      initialValue: value,
      isExpanded: true,
      items: [
        for (final v in values)
          DropdownMenuItem<T>(
            value: v,
            child: Text(text(v), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        _server.clearField(field);
        onChanged(v);
      },
      validator: required ? _localized<T>(l, _required) : null,
      decoration: InputDecoration(
        labelText: label,
        errorText: _server.field(l, field),
        errorMaxLines: 3,
        floatingLabelBehavior: required ? null : FloatingLabelBehavior.always,
      ),
    );
  }
}
