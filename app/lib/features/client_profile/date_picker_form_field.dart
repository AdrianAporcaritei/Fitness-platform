import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';

/// A read-only field that opens a date picker, with a button to clear it.
class DatePickerFormField extends StatelessWidget {
  const DatePickerFormField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.initialPickerDate,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Where the picker opens when there is no value yet.
  final DateTime initialPickerDate;
  final ValueChanged<DateTime?> onChanged;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final current = value;
    final picked = await showDatePicker(
      context: context,
      // A saved day before [firstDate] (e.g. overdue) cannot preselect.
      initialDate: current == null || current.isBefore(firstDate)
          ? initialPickerDate
          : current,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final value = this.value;
    final text = value == null
        ? ''
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .format(value);
    return TextFormField(
      // A new key per value rebuilds the field with the new text.
      key: ValueKey(text),
      initialValue: text,
      readOnly: true,
      onTap: () => _pick(context),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 3,
        suffixIcon: value == null
            ? const Icon(Icons.calendar_today, size: 18)
            : IconButton(
                tooltip: l.clearDate,
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () => onChanged(null),
              ),
      ),
    );
  }
}
