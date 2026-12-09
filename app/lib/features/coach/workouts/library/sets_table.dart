import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/text_styles.dart';
import 'draft_text_field.dart';
import 'workout_draft.dart';
import 'workout_labels.dart';

/// Applies one [WorkoutDraft] operation to the editor's draft.
typedef DraftEdit = void Function(WorkoutDraft Function(WorkoutDraft) op);

final _digits = [FilteringTextInputFormatter.digitsOnly];
final _decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

/// Compact input decoration for one cell of the sets table; [error] only
/// colours the border, the message is shown under the row.
InputDecoration _cellDecoration({required bool error}) => InputDecoration(
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
  error: error ? const SizedBox.shrink() : null,
);

/// The sets of one exercise card: one compact row per set (type, reps, kg,
/// RPE), messages under a row with errors, and **Add set** (not when
/// [readOnly]).
class SetsTable extends StatelessWidget {
  const SetsTable({
    super.key,
    required this.exercise,
    required this.index,
    required this.errors,
    required this.onEdit,
    this.fieldKey,
    this.readOnly = false,
  });

  final DraftExercise exercise;
  final int index;
  final Map<String, String> errors;
  final DraftEdit onEdit;
  final GlobalKey Function(String path)? fieldKey;

  /// Shows the sets without letting them change.
  final bool readOnly;

  String get _prefix => 'exercises[$index]';

  Widget _keyed(String path, Widget child) {
    final key = fieldKey?.call(path);
    return key == null ? child : KeyedSubtree(key: key, child: child);
  }

  String? _message(AppLocalizations l, String path) {
    final code = errors[path];
    return code == null ? null : fieldErrorMessage(l, code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sets = exercise.sets;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SetsHeader(),
        for (var j = 0; j < sets.length; j++) _setRow(context, l, j),
        if (!readOnly)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: sets.length >= maxDraftSets
                  ? null
                  : () => onEdit((d) => d.addSet(index)),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l.workoutAddSet),
            ),
          ),
      ],
    );
  }

  Widget _setRow(BuildContext context, AppLocalizations l, int j) {
    final s = exercise.sets[j];
    final path = '$_prefix.sets[$j]';
    void update(DraftSet next) => onEdit((d) => d.updateSet(index, j, next));

    Widget cell(
      String field,
      String value,
      List<TextInputFormatter> formatters,
      DraftSet Function(String) change,
    ) {
      final p = '$path.$field';
      return Expanded(
        flex: 2,
        child: _keyed(
          p,
          DraftTextField(
            key: ValueKey(p),
            value: value,
            onChanged: (v) => update(change(v)),
            enabled: !readOnly,
            keyboardType: formatters == _digits
                ? TextInputType.number
                : const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: formatters,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
            decoration: _cellDecoration(error: errors.containsKey(p)),
          ),
        ),
      );
    }

    final typePath = '$path.setType';
    final rowErrors = [
      for (final (field, label) in [
        ('setType', l.workoutSetType),
        ('reps', l.workoutReps),
        ('weightKg', l.workoutWeight),
        ('rpe', l.workoutRpe),
      ])
        if (_message(l, '$path.$field') case final m?) '$label: $m',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: _SetsHeader.numberWidth,
                child: Text(
                  '${j + 1}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium!.muted,
                ),
              ),
              const SizedBox(width: _SetsHeader.gap),
              Expanded(
                flex: 3,
                child: _keyed(
                  typePath,
                  _SetTypeCell(
                    value: s.setType,
                    error: errors.containsKey(typePath),
                    onChanged: readOnly
                        ? null
                        : (t) => update(s.copyWith(setType: t)),
                  ),
                ),
              ),
              const SizedBox(width: _SetsHeader.gap),
              cell('reps', s.reps, _digits, (v) => s.copyWith(reps: v)),
              const SizedBox(width: _SetsHeader.gap),
              cell(
                'weightKg',
                s.weight,
                _decimal,
                (v) => s.copyWith(weight: v),
              ),
              const SizedBox(width: _SetsHeader.gap),
              cell('rpe', s.rpe, _decimal, (v) => s.copyWith(rpe: v)),
              SizedBox(
                width: _SetsHeader.removeWidth,
                child: readOnly
                    ? null
                    : IconButton(
                        tooltip: l.workoutRemoveSet,
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        color: AppTokens.textSubtle,
                        onPressed: exercise.sets.length <= 1
                            ? null
                            : () => onEdit((d) => d.removeSet(index, j)),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ],
          ),
          for (final m in rowErrors)
            Padding(
              padding: const EdgeInsets.only(
                left: _SetsHeader.numberWidth + _SetsHeader.gap,
                top: 4,
              ),
              child: Text(
                m,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppTokens.errorText),
              ),
            ),
        ],
      ),
    );
  }
}

/// Column titles of the sets table; also holds the fixed column widths.
class _SetsHeader extends StatelessWidget {
  const _SetsHeader();

  static const numberWidth = 24.0;
  static const removeWidth = 36.0;
  static const gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget title(String text, int flex) => Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium?.subtle,
      ),
    );
    return Row(
      children: [
        SizedBox(
          width: numberWidth,
          child: Text(
            l.workoutSetNumber,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.subtle,
          ),
        ),
        const SizedBox(width: gap),
        title(l.workoutSetType, 3),
        const SizedBox(width: gap),
        title(l.workoutReps, 2),
        const SizedBox(width: gap),
        title(l.workoutWeight, 2),
        const SizedBox(width: gap),
        title(l.workoutRpe, 2),
        const SizedBox(width: removeWidth),
      ],
    );
  }
}

class _SetTypeCell extends StatelessWidget {
  const _SetTypeCell({
    required this.value,
    required this.error,
    required this.onChanged,
  });

  final SetType value;
  final bool error;

  /// Null disables the dropdown.
  final ValueChanged<SetType>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final types = [
      for (final t in SetType.values)
        if (t != SetType.$unknown || t == value) t,
    ];
    return InputDecorator(
      decoration: _cellDecoration(error: error)
          .copyWith(contentPadding: const EdgeInsets.fromLTRB(8, 4, 2, 4)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SetType>(
          value: value,
          isDense: true,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodySmall,
          iconSize: 18,
          items: [
            for (final t in types)
              DropdownMenuItem(
                value: t,
                child: Text(
                  setTypeLabel(l, t),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: switch (onChanged) {
            final onChanged? => (t) {
              if (t != null && t != value) onChanged(t);
            },
            null => null,
          },
        ),
      ),
    );
  }
}
