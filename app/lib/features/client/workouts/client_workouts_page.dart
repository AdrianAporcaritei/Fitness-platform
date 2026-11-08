import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../client_workouts_repository.dart';
import 'client_workout_card.dart';

/// The client's workouts: Upcoming and History (`?tab=history`), each a list
/// that grows by one page at a time.
class ClientWorkoutsPage extends ConsumerWidget {
  const ClientWorkoutsPage({super.key, required this.history});

  final bool history;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < listNarrowBreakpoint
            ? 16.0
            : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text(l.clientUpcoming)),
                  ButtonSegment(value: true, label: Text(l.clientHistory)),
                ],
                selected: {history},
                onSelectionChanged: (s) => context.go(
                  s.first ? Routes.workoutsHistory : Routes.workouts,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // A new key per tab so each starts at its first page.
            _PagedList(key: ValueKey(history), history: history),
          ],
        );
      },
    );
  }
}

class _PagedList extends ConsumerStatefulWidget {
  const _PagedList({super.key, required this.history});

  final bool history;

  @override
  ConsumerState<_PagedList> createState() => _PagedListState();
}

class _PagedListState extends ConsumerState<_PagedList> {
  int _pages = 1;

  FutureProvider<ClientWorkoutPage> _provider(int page) => widget.history
      ? clientHistoryProvider(page)
      : clientUpcomingProvider(page);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loaded = <ClientWorkoutSummary>[];
    ClientWorkoutPage? last;
    for (var i = 0; i < _pages; i++) {
      final result = ref.watch(_provider(i));
      final page = result.value;
      if (page == null) {
        if (result.hasError) return _error(l, i, result.error);
        return Column(
          children: [
            ..._cards(loaded),
            const ListCentered(child: CircularProgressIndicator()),
          ],
        );
      }
      loaded.addAll(page.items);
      last = page;
    }
    if (loaded.isEmpty) {
      return ListMessage(
        icon: widget.history ? Icons.history : Icons.event_available,
        title: widget.history ? l.clientHistory : l.clientUpcoming,
        action: const SizedBox.shrink(),
      );
    }
    final more = last != null && _pages < last.totalPages;
    return Column(
      children: [
        ..._cards(loaded),
        if (more)
          OutlinedButton(
            onPressed: () => setState(() => _pages++),
            child: Text(l.nextPage),
          ),
      ],
    );
  }

  List<Widget> _cards(List<ClientWorkoutSummary> items) => [
    for (final w in items)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClientWorkoutCard(workout: w),
      ),
  ];

  Widget _error(AppLocalizations l, int page, Object? error) => ListMessage(
    icon: Icons.error_outline,
    title: switch (error) {
      final ApiError e => errorMessage(l, e),
      _ => l.error_UNKNOWN,
    },
    action: OutlinedButton(
      onPressed: () => ref.invalidate(_provider(page)),
      child: Text(l.retry),
    ),
  );
}
