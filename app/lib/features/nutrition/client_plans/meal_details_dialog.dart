import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../meal_plans/meal_plan_labels.dart';

const _maxNameLength = 60;
final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// Asks for a meal's type, optional name (up to 60) and optional time
/// (HH:mm). [initial] fills the fields when editing. Returns null when
/// cancelled.
Future<ClientMealRequest?> showMealDetailsDialog(
  BuildContext context, {
  Meal? initial,
}) => showDialog<ClientMealRequest>(
  context: context,
  builder: (_) => _MealDetailsDialog(initial: initial),
);

class _MealDetailsDialog extends StatefulWidget {
  const _MealDetailsDialog({this.initial});

  final Meal? initial;

  @override
  State<_MealDetailsDialog> createState() => _MealDetailsDialogState();
}

class _MealDetailsDialogState extends State<_MealDetailsDialog> {
  // The generated enum's unknown fallback is not a dropdown item.
  late MealType _type = switch (widget.initial?.mealType) {
    null || MealType.$unknown => MealType.breakfast,
    final type => type,
  };
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _time = TextEditingController(text: _initialTime());
  String? _nameCode;
  String? _timeCode;

  String _initialTime() {
    final t = widget.initial?.timeOfDay ?? '';
    return t.length >= 5 ? t.substring(0, 5) : t;
  }

  @override
  void dispose() {
    _name.dispose();
    _time.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final time = _time.text.trim();
    final nameCode = name.length > _maxNameLength ? 'TOO_LONG' : null;
    final timeCode = time.isEmpty || _timePattern.hasMatch(time)
        ? null
        : 'INVALID';
    if (nameCode != null || timeCode != null) {
      setState(() {
        _nameCode = nameCode;
        _timeCode = timeCode;
      });
      return;
    }
    Navigator.of(context).pop(
      ClientMealRequest(
        mealType: _type,
        name: name.isEmpty ? null : name,
        timeOfDay: time.isEmpty ? null : time,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial == null ? l.mealAdd : l.mealDetailsEditTitle),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<MealType>(
              key: const Key('meal-details-type'),
              initialValue: _type,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.mealType),
              items: [
                for (final t in const [
                  MealType.breakfast,
                  MealType.lunch,
                  MealType.dinner,
                  MealType.snack,
                ])
                  DropdownMenuItem(value: t, child: Text(mealTypeLabel(l, t))),
              ],
              onChanged: (t) {
                if (t != null) setState(() => _type = t);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('meal-details-name'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l.mealName,
                errorText: _nameCode == null
                    ? null
                    : fieldErrorMessage(l, _nameCode!),
              ),
              onChanged: (_) => setState(() => _nameCode = null),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('meal-details-time'),
              controller: _time,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: l.mealTime,
                errorText: _timeCode == null ? null : l.mealTimeInvalid,
              ),
              onChanged: (_) => setState(() => _timeCode = null),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l.save)),
      ],
    );
  }
}
