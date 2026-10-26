import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../exercises/exercise_filters.dart';
import '../exercises/exercise_labels.dart';
import '../exercises/exercise_list_query.dart';
import '../exercises/exercises_repository.dart';

/// The exercise library inside the workout editor: search, muscle, equipment
/// and scope (kept here, not in the URL), a **+** per row and **Load more**.
/// Shown as the editor's right panel, or in a full-screen sheet ([onClose]).
class ExercisePicker extends ConsumerStatefulWidget {
  const ExercisePicker({
    super.key,
    required this.onAdd,
    this.canAdd = true,
    this.status,
    this.onClose,
  });

  final ValueChanged<ExerciseListItem> onAdd;

  /// False disables every **+** (the workout is full).
  final bool canAdd;

  /// A line under the title, e.g. "3 exercises added" in the sheet.
  final String? status;

  /// Shows a close button next to the title.
  final VoidCallback? onClose;

  @override
  ConsumerState<ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends ConsumerState<ExercisePicker> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;

  /// Search and filters; always page 0, the pages loaded are [_pageCount].
  var _query = const ExerciseListQuery();
  var _pageCount = 1;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// A new search or filter starts again with the first page only.
  void _show(ExerciseListQuery query) => setState(() {
    _query = query;
    _pageCount = 1;
  });

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) _show(_query.withSearch(value));
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    _show(const ExerciseListQuery());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = Text(
      l.workoutPickerTitle,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    );
    final onClose = widget.onClose;
    final status = widget.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: title),
            if (onClose != null)
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        if (status != null)
          Text(status, style: const TextStyle(color: AppTokens.textMuted)),
        const SizedBox(height: 12),
        ExerciseFilters(
          search: _search,
          query: _query,
          onSearchChanged: _onSearchChanged,
          onChanged: _show,
          dense: true,
        ),
        const SizedBox(height: 12),
        Expanded(child: _results(context)),
      ],
    );
  }

  Widget _results(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = <ExerciseListItem>[];
    ExerciseListPage? last;
    AsyncValue<ExerciseListPage>? pending;
    for (var p = 0; p < _pageCount; p++) {
      final result = ref.watch(exerciseListProvider(_query.withPage(p)));
      final page = result.value;
      if (page == null || result.hasError) {
        pending = result;
        break;
      }
      items.addAll(page.items);
      last = page;
    }

    final Widget? footer;
    if (pending != null && pending.hasError && !pending.isLoading) {
      final error = pending.error;
      footer = Column(
        children: [
          Text(
            errorMessage(
              l,
              error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => ref.invalidate(exerciseListProvider),
            child: Text(l.retry),
          ),
        ],
      );
    } else if (pending != null) {
      footer = const Center(child: CircularProgressIndicator());
    } else if (items.isEmpty) {
      footer = _query.hasFilters
          ? Column(
              children: [
                Text(l.exercisesEmptyFiltered, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _clearFilters,
                  child: Text(l.exercisesClearFilters),
                ),
              ],
            )
          : Text(l.exercisesEmpty, textAlign: TextAlign.center);
    } else if (last != null && last.page + 1 < last.totalPages) {
      footer = Center(
        child: OutlinedButton(
          onPressed: () => setState(() => _pageCount++),
          child: Text(l.workoutPickerLoadMore),
        ),
      );
    } else {
      footer = null;
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final item in items)
          _PickerRow(
            item: item,
            onAdd: widget.canAdd ? () => widget.onAdd(item) : null,
          ),
        if (footer != null)
          Padding(padding: const EdgeInsets.only(top: 12), child: footer),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.item, required this.onAdd});

  final ExerciseListItem item;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final equipment = item.equipment;
    final details = [
      muscleGroupLabel(l, item.primaryMuscleGroup),
      if (equipment != null) equipmentLabel(l, equipment),
      if (item.scope == ExerciseScope.mine) l.exerciseMineBadge,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTokens.surface,
          border: Border.all(color: AppTokens.border),
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.workoutAddExercise,
                onPressed: onAdd,
                color: AppTokens.accent,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
