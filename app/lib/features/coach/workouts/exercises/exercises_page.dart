import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../workouts_tabs.dart';
import 'exercise_labels.dart';
import 'exercise_list_query.dart';
import 'exercises_repository.dart';

/// Below this width the page uses phone gutters.
const _narrowBreakpoint = 600.0;

/// The exercise library: search, muscle / equipment / scope filters and
/// server-side paging, all kept in the URL ([query]).
class ExercisesPage extends ConsumerStatefulWidget {
  const ExercisesPage({super.key, required this.query});

  final ExerciseListQuery query;

  @override
  ConsumerState<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends ConsumerState<ExercisesPage> {
  static const _searchDelay = Duration(milliseconds: 300);

  late final _search = TextEditingController(text: widget.query.search);
  Timer? _debounce;

  @override
  void didUpdateWidget(ExercisesPage old) {
    super.didUpdateWidget(old);
    // The URL changed from outside the field (clear filters, back button).
    if (widget.query.search != _search.text && _debounce?.isActive != true) {
      _search.text = widget.query.search;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _show(ExerciseListQuery query) {
    final params = query.toQueryParameters();
    context.go(
      Uri(
        path: Routes.coachExercises,
        queryParameters: params.isEmpty ? null : params,
      ).toString(),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      if (mounted) _show(widget.query.withSearch(value));
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _search.clear();
    _show(const ExerciseListQuery());
  }

  void _reload() => ref.invalidate(exerciseListProvider);

  /// An empty page after the last one.
  bool _isPastEnd(ExerciseListPage page) =>
      page.items.isEmpty &&
      widget.query.page > 0 &&
      widget.query.page >= page.totalPages;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    final result = ref.watch(exerciseListProvider(query));

    final page = result.value;
    if (page != null && _isPastEnd(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(query.withPage(max(0, page.totalPages - 1)));
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrowBreakpoint;
        final gutter = narrow ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            WorkoutsTabs(location: Routes.coachExercises),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => context.go(Routes.coachExerciseNew),
                child: Text(l.exercisesNew),
              ),
            ),
            const SizedBox(height: 16),
            _Toolbar(
              search: _search,
              query: query,
              onSearchChanged: _onSearchChanged,
              onChanged: _show,
            ),
            const SizedBox(height: 16),
            if (result.hasError && !result.isLoading)
              _Message(
                icon: Icons.cloud_off_outlined,
                title: l.exercisesLoadError,
                body: errorMessage(l, switch (result.error) {
                  final ApiError e => e,
                  _ => const ApiError(code: 'UNKNOWN'),
                }),
                action: OutlinedButton(
                  onPressed: _reload,
                  child: Text(l.retry),
                ),
              )
            else if (page != null)
              // After invalidate or Retry the previous rows stay visible while
              // reloading; a new filter or page shows the spinner instead.
              _buildPage(context, page)
            else
              const _Centered(child: CircularProgressIndicator()),
          ],
        );
      },
    );
  }

  Widget _buildPage(BuildContext context, ExerciseListPage page) {
    final l = AppLocalizations.of(context);
    final query = widget.query;
    if (page.items.isEmpty) {
      if (_isPastEnd(page)) {
        return const _Centered(child: CircularProgressIndicator());
      }
      return query.hasFilters
          ? _Message(
              icon: Icons.search_off,
              title: l.exercisesEmptyFiltered,
              action: OutlinedButton(
                onPressed: _clearFilters,
                child: Text(l.exercisesClearFilters),
              ),
            )
          : _Message(
              icon: Icons.fitness_center,
              title: l.exercisesEmpty,
              action: FilledButton(
                onPressed: () => context.go(Routes.coachExerciseNew),
                child: Text(l.exercisesNew),
              ),
            );
    }
    final first = page.page * page.size + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in page.items) _ExerciseRow(item),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              l.clientsRange(
                first,
                first + page.items.length - 1,
                page.totalItems,
              ),
              style: const TextStyle(color: AppTokens.textSubtle),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: l.previousPage,
              onPressed: page.page > 0
                  ? () => _show(query.withPage(page.page - 1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l.nextPage,
              onPressed: page.page + 1 < page.totalPages
                  ? () => _show(query.withPage(page.page + 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.search,
    required this.query,
    required this.onSearchChanged,
    required this.onChanged,
  });

  final TextEditingController search;
  final ExerciseListQuery query;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ExerciseListQuery> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: TextField(
            controller: search,
            onChanged: onSearchChanged,
            maxLength: 100,
            decoration: InputDecoration(
              hintText: l.exercisesSearchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              counterText: '',
            ),
          ),
        ),
        SizedBox(
          width: 200,
          child: DropdownButtonFormField<MuscleGroup?>(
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
          ),
        ),
        SizedBox(
          width: 200,
          child: DropdownButtonFormField<Equipment?>(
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
          ),
        ),
        SegmentedButton<ExerciseListScope>(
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
        ),
      ],
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow(this.item);

  final ExerciseListItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final equipment = item.equipment;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTokens.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppTokens.border),
          borderRadius: BorderRadius.circular(AppTokens.radius),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radius),
          onTap: () => context.go(Routes.coachExercise(item.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _Tag(
                            muscleGroupLabel(l, item.primaryMuscleGroup),
                            accent: true,
                          ),
                          if (equipment != null)
                            _Tag(equipmentLabel(l, equipment)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (item.scope == ExerciseScope.mine) ...[
                  const SizedBox(width: 8),
                  _Tag(l.exerciseMineBadge, accent: true),
                ],
                const Icon(Icons.chevron_right, color: AppTokens.textSubtle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: accent ? AppTokens.accentSurface : AppTokens.surface3,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: accent ? AppTokens.accent : AppTokens.textMuted,
        ),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final body = this.body;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTokens.textSubtle),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          ],
          const SizedBox(height: 20),
          action,
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Center(child: child),
  );
}
