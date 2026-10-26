import 'package:flutter/material.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/l10n/app_localizations.dart';
import 'exercise_labels.dart';
import 'exercise_list_query.dart';

/// Search, muscle, equipment and scope controls for the exercise library.
/// Used by the library page and by the workout editor's exercise picker.
/// [dense] stacks the controls for a narrow panel or sheet.
class ExerciseFilters extends StatelessWidget {
  const ExerciseFilters({
    super.key,
    required this.search,
    required this.query,
    required this.onSearchChanged,
    required this.onChanged,
    this.dense = false,
  });

  final TextEditingController search;
  final ExerciseListQuery query;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ExerciseListQuery> onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final searchField = TextField(
      controller: search,
      onChanged: onSearchChanged,
      maxLength: 100,
      decoration: InputDecoration(
        hintText: l.exercisesSearchHint,
        prefixIcon: const Icon(Icons.search, size: 20),
        isDense: true,
        counterText: '',
      ),
    );
    final muscle = DropdownButtonFormField<MuscleGroup?>(
      key: ValueKey(query.muscle),
      initialValue: query.muscle,
      isDense: true,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l.exercisesFilterMuscle,
        isDense: true,
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(l.exercisesFilterAny)),
        for (final m in MuscleGroup.$valuesDefined)
          DropdownMenuItem(value: m, child: Text(muscleGroupLabel(l, m))),
      ],
      onChanged: (m) => onChanged(query.withMuscle(m)),
    );
    final equipment = DropdownButtonFormField<Equipment?>(
      key: ValueKey(query.equipment),
      initialValue: query.equipment,
      isDense: true,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l.exercisesFilterEquipment,
        isDense: true,
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(l.exercisesFilterAny)),
        for (final e in Equipment.$valuesDefined)
          DropdownMenuItem(value: e, child: Text(equipmentLabel(l, e))),
      ],
      onChanged: (e) => onChanged(query.withEquipment(e)),
    );
    final scope = SegmentedButton<ExerciseListScope>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ExerciseListScope.all,
          label: Text(l.exercisesScopeAll),
        ),
        ButtonSegment(
          value: ExerciseListScope.global,
          label: Text(l.exercisesScopeGlobal),
        ),
        ButtonSegment(
          value: ExerciseListScope.mine,
          label: Text(l.exercisesScopeMine),
        ),
      ],
      selected: {query.scope},
      onSelectionChanged: (s) => onChanged(query.withScope(s.first)),
    );
    if (dense) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchField,
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: muscle),
              const SizedBox(width: 8),
              Expanded(child: equipment),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: scope,
          ),
        ],
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: searchField,
        ),
        SizedBox(width: 200, child: muscle),
        SizedBox(width: 200, child: equipment),
        scope,
      ],
    );
  }
}
