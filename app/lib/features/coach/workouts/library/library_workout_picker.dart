import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import 'workout_list_query.dart';
import 'workouts_repository.dart';

/// A search field (debounced) over the coach's workout library and the list of
/// matches; tapping a row reports it through [onSelected]. [selectedId] marks
/// the chosen row.
class LibraryWorkoutPicker extends ConsumerStatefulWidget {
  const LibraryWorkoutPicker({
    super.key,
    required this.onSelected,
    this.selectedId,
    this.listHeight = 200,
  });

  final ValueChanged<WorkoutListItem> onSelected;
  final String? selectedId;
  final double listHeight;

  @override
  ConsumerState<LibraryWorkoutPicker> createState() =>
      _LibraryWorkoutPickerState();
}

class _LibraryWorkoutPickerState extends ConsumerState<LibraryWorkoutPicker> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;
  var _searchText = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) setState(() => _searchText = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: l.workoutsSearchHint,
            prefixIcon: const Icon(Icons.search, size: 20),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(height: widget.listHeight, child: _list(l)),
      ],
    );
  }

  Widget _list(AppLocalizations l) {
    final result = ref.watch(
      workoutListProvider(WorkoutListQuery(search: _searchText)),
    );
    final page = result.value;
    if (result.hasError && !result.isLoading) {
      final error = result.error;
      return Center(
        child: Text(
          errorMessage(
            l,
            error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
          ),
        ),
      );
    }
    if (page == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      children: [
        for (final w in page.items)
          ListTile(
            dense: true,
            selected: widget.selectedId == w.id,
            title: Text(w.name),
            subtitle: Text(l.workoutExerciseCount(w.exerciseCount)),
            onTap: () => widget.onSelected(w),
          ),
      ],
    );
  }
}
