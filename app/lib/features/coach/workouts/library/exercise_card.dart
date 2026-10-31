import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../exercises/exercise_labels.dart';
import 'draft_text_field.dart';
import 'sets_table.dart';
import 'workout_draft.dart';

/// One exercise of the workout editor: drag handle, name, muscle, deleted
/// mark, rest, notes, sets table, menu, superset bar and collapse. Every action
/// calls [onEdit] with the matching [WorkoutDraft] operation. When [readOnly]
/// only folding works: no drag handle, menu or inputs.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.index,
    required this.groupedWithPrevious,
    required this.groupedWithNext,
    required this.isLast,
    required this.errors,
    required this.onEdit,
    this.fieldKey,
    this.readOnly = false,
  });

  final DraftExercise exercise;

  /// Position in the workout; also the drag index and the error path index.
  final int index;
  final bool groupedWithPrevious;
  final bool groupedWithNext;

  /// Hides **Group with next**.
  final bool isLast;

  /// Field path (server paths, e.g. `exercises[0].sets[1].reps`) to error
  /// code, for the whole workout.
  final Map<String, String> errors;
  final DraftEdit onEdit;

  /// Key for the widget showing a field path (or `exercises[i]` for the card),
  /// so the page can scroll an error into view.
  final GlobalKey Function(String path)? fieldKey;

  /// Shows the exercise without letting it change.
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
    final e = exercise;
    final grouped = groupedWithPrevious || groupedWithNext;
    // Errors the card has no field for (e.g. `exerciseId`, `sets`).
    final cardErrors = [
      for (final field in ['exerciseId', 'supersetGroup', 'sets'])
        ?_message(l, '$_prefix.$field'),
    ];
    return _keyed(
      _prefix,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (grouped && !groupedWithPrevious)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.link, size: 16, color: AppTokens.accent),
                  const SizedBox(width: 6),
                  Text(
                    l.workoutSuperset,
                    style: const TextStyle(
                      color: AppTokens.accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.surface,
              border: Border.all(
                color: grouped ? AppTokens.accent : AppTokens.border,
              ),
              borderRadius: BorderRadius.circular(AppTokens.radius),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, l),
                  if (!e.collapsed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                      child: _body(l),
                    ),
                  for (final message in cardErrors)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Text(
                        message,
                        style: const TextStyle(color: AppTokens.errorText),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations l) {
    final e = exercise;
    final muscle = e.primaryMuscleGroup;
    final deletedMark = e.deleted ? const _DeletedMark() : null;
    return Row(
      children: [
        if (readOnly)
          const SizedBox(width: 8)
        else
          ReorderableDragStartListener(
            index: index,
            child: Tooltip(
              message: l.workoutReorder,
              child: const MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.drag_indicator,
                    color: AppTokens.textSubtle,
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: e.collapsed
              ? Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${e.name} · ${l.workoutSetsSummary(e.sets.length)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    ?deletedMark,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            e.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        ?deletedMark,
                      ],
                    ),
                    if (muscle != null && muscle != MuscleGroup.$unknown)
                      Text(
                        muscleGroupLabel(l, muscle),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTokens.textMuted,
                        ),
                      ),
                  ],
                ),
        ),
        IconButton(
          tooltip: e.collapsed ? l.workoutExpand : l.workoutCollapse,
          onPressed: () => onEdit((d) => d.toggleCollapsed(index)),
          icon: Icon(e.collapsed ? Icons.expand_more : Icons.expand_less),
        ),
        if (!readOnly)
          PopupMenuButton<void>(
            icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
            itemBuilder: (_) => [
              if (!isLast && !groupedWithNext)
                PopupMenuItem(
                  onTap: () => onEdit((d) => d.groupWithNext(index)),
                  child: Text(l.workoutGroupWithNext),
                ),
              if (groupedWithPrevious || groupedWithNext)
                PopupMenuItem(
                  onTap: () => onEdit((d) => d.ungroup(index)),
                  child: Text(l.workoutUngroup),
                ),
              PopupMenuItem(
                onTap: () => onEdit((d) => d.removeExercise(index)),
                child: Text(
                  l.workoutRemoveExercise,
                  style: const TextStyle(color: AppTokens.errorText),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _body(AppLocalizations l) {
    final e = exercise;
    final restPath = '$_prefix.restSeconds';
    final notesPath = '$_prefix.coachNotes';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: _keyed(
                restPath,
                DraftTextField(
                  key: ValueKey(restPath),
                  value: e.rest,
                  onChanged: (v) =>
                      onEdit((d) => d.updateExercise(index, rest: v)),
                  enabled: !readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l.workoutRest,
                    isDense: true,
                    errorText: _message(l, restPath),
                    errorMaxLines: 3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _keyed(
                notesPath,
                DraftTextField(
                  key: ValueKey(notesPath),
                  value: e.notes,
                  onChanged: (v) =>
                      onEdit((d) => d.updateExercise(index, notes: v)),
                  enabled: !readOnly,
                  keyboardType: TextInputType.multiline,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l.workoutCoachNotes,
                    isDense: true,
                    errorText: _message(l, notesPath),
                    errorMaxLines: 3,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SetsTable(
          exercise: e,
          index: index,
          errors: errors,
          onEdit: onEdit,
          fieldKey: fieldKey,
          readOnly: readOnly,
        ),
      ],
    );
  }
}

class _DeletedMark extends StatelessWidget {
  const _DeletedMark();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 8),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppTokens.errorSurface,
      border: Border.all(color: AppTokens.errorBorder),
      borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
    ),
    child: Text(
      AppLocalizations.of(context).workoutExerciseDeleted,
      style: const TextStyle(fontSize: 11, color: AppTokens.errorText),
    ),
  );
}
