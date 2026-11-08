import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../coach/workouts/library/workout_labels.dart';
import '../../workout_results/set_text.dart';

/// Saves one set; true when the server accepted it. The caller shows the
/// error and keeps the server's set as [SetLogRow.set].
typedef LogSet = Future<bool> Function(LogSetRequest request);

final _digits = [FilteringTextInputFormatter.digitsOnly];
final _decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

/// One set while logging: type, reps / kg / RPE (the logged values, else the
/// planned ones) and a tick. Ticking saves the field values, unticking saves
/// `done: false`, and editing a ticked set saves when focus leaves the row.
/// A failed save puts the row back to [set], the server's state.
class SetLogRow extends StatefulWidget {
  const SetLogRow({
    super.key,
    required this.set,
    required this.onLog,
    this.enabled = true,
  });

  final ClientWorkoutSetResponse set;
  final LogSet onLog;
  final bool enabled;

  @override
  State<SetLogRow> createState() => _SetLogRowState();
}

class _SetLogRowState extends State<SetLogRow> {
  final _reps = TextEditingController();
  final _kg = TextEditingController();
  final _rpe = TextEditingController();

  /// The tick shown while its save is in flight.
  bool? _pendingDone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fill(widget.set);
  }

  @override
  void didUpdateWidget(SetLogRow old) {
    super.didUpdateWidget(old);
    if (old.set != widget.set) _fill(widget.set);
  }

  @override
  void dispose() {
    _reps.dispose();
    _kg.dispose();
    _rpe.dispose();
    super.dispose();
  }

  void _fill(ClientWorkoutSetResponse s) {
    _reps.text = '${s.actualReps ?? s.plannedReps}';
    _kg.text = _num(s.actualWeightKg ?? s.plannedWeightKg);
    _rpe.text = _num(s.actualRpe ?? s.plannedRpe);
  }

  static String _num(num? v) => v == null ? '' : numText(v);

  static num? _parse(String text) {
    final t = text.trim().replaceAll(',', '.');
    return t.isEmpty ? null : num.tryParse(t);
  }

  int? get _repsValue => int.tryParse(_reps.text.trim());

  LogSetRequest _doneRequest() => LogSetRequest(
    done: true,
    actualReps: _repsValue,
    actualWeightKg: _parse(_kg.text),
    actualRpe: _parse(_rpe.text),
  );

  Future<void> _save(LogSetRequest request, {bool? tick}) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _pendingDone = tick;
    });
    final ok = await widget.onLog(request);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _pendingDone = null;
      if (!ok) _fill(widget.set);
    });
  }

  void _toggle(bool? value) {
    final done = value ?? false;
    _save(done ? _doneRequest() : const LogSetRequest(done: false), tick: done);
  }

  /// Leaving a ticked row with changed values saves them.
  void _onFocusChange(bool hasFocus) {
    final s = widget.set;
    if (hasFocus || !s.done || _saving || !widget.enabled) return;
    final r = _doneRequest();
    final changed =
        r.actualReps != s.actualReps ||
        r.actualWeightKg != s.actualWeightKg ||
        r.actualRpe != s.actualRpe;
    if (changed) _save(r);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.set;
    final done = _pendingDone ?? s.done;
    final editable = widget.enabled && !_saving;
    Widget field(String kind, TextEditingController c, bool decimal) =>
        Expanded(
          flex: 2,
          child: TextField(
            key: ValueKey('set-$kind-${s.id}'),
            controller: c,
            enabled: editable,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
            keyboardType: decimal
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.number,
            inputFormatters: decimal ? _decimal : _digits,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            ),
          ),
        );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _onFocusChange,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: done ? AppTokens.successSurface : null,
          borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        ),
        child: Row(
          children: [
            SizedBox(
              width: SetLogHeader.numberWidth,
              child: Text(
                '${s.setNumber}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTokens.textMuted),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                setTypeLabel(l, s.setType),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTokens.textMuted,
                ),
              ),
            ),
            field('reps', _reps, false),
            const SizedBox(width: SetLogHeader.gap),
            field('kg', _kg, true),
            const SizedBox(width: SetLogHeader.gap),
            field('rpe', _rpe, true),
            SizedBox(
              width: SetLogHeader.tickWidth,
              child: Checkbox(
                key: ValueKey('set-done-${s.id}'),
                value: done,
                onChanged: editable ? _toggle : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Column labels above the [SetLogRow]s of one exercise.
class SetLogHeader extends StatelessWidget {
  const SetLogHeader({super.key});

  static const numberWidth = 28.0;
  static const tickWidth = 48.0;
  static const gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const style = TextStyle(fontSize: 12, color: AppTokens.textSubtle);
    Widget label(String text, int flex) => Expanded(
      flex: flex,
      child: Text(text, textAlign: TextAlign.center, style: style),
    );
    return Row(
      children: [
        const SizedBox(width: numberWidth),
        Expanded(flex: 3, child: Text(l.workoutSetType, style: style)),
        label(l.workoutReps, 2),
        const SizedBox(width: gap),
        label(l.workoutWeight, 2),
        const SizedBox(width: gap),
        label(l.workoutRpe, 2),
        const SizedBox(width: tickWidth),
      ],
    );
  }
}
