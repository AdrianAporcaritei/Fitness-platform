import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/ui/app_card.dart';
import '../coach/workouts/calendar/calendar_dates.dart';
import 'overview_meals.dart';
import 'overview_repository.dart';
import 'overview_selection.dart';
import 'overview_tiles.dart';
import 'overview_week_chart.dart';
import 'overview_workouts.dart';

export 'overview_workouts.dart' show OverviewWorkoutActions;

/// Width from which the tiles sit four in a row and meals and workout side by
/// side.
const overviewWideBreakpoint = 840.0;

/// Width from which the tiles sit two in a row.
const _overviewTwoColumns = 480.0;

/// A client's overview (spec §3): the week header, the chosen day's tiles,
/// meals and workouts, and the week chart that picks the day. Not scrollable
/// itself: the host places it in its list.
///
/// The first load lets the server pick the client's today; arrows and bars
/// then request explicit days. While the next day loads the previous one
/// stays visible under a thin progress bar.
class OverviewView extends ConsumerStatefulWidget {
  const OverviewView({
    super.key,
    required this.clientId,
    required this.isCoach,
    this.actions,
  });

  final String clientId;

  /// The coach's view is read-only: cards open the booking.
  final bool isCoach;

  /// Buttons under the client's workout cards; ignored for the coach.
  final OverviewWorkoutActions? actions;

  @override
  ConsumerState<OverviewView> createState() => _OverviewViewState();
}

class _OverviewViewState extends ConsumerState<OverviewView> {
  /// Null until the first response says which day is today.
  OverviewSelection? _selection;

  /// False until the user moves: the first request sends no date.
  bool _moved = false;

  /// The last overview shown, kept while the next key loads.
  ClientOverview? _shown;

  @override
  void didUpdateWidget(OverviewView old) {
    super.didUpdateWidget(old);
    if (old.clientId != widget.clientId) {
      _selection = null;
      _moved = false;
      _shown = null;
    }
  }

  ({String clientId, DateTime? date}) get _key =>
      (clientId: widget.clientId, date: _moved ? _selection!.chosen : null);

  void _go(OverviewSelection s) => setState(() {
    _selection = s;
    _moved = true;
  });

  @override
  Widget build(BuildContext context) {
    final key = _key;
    final result = ref.watch(overviewProvider(key));
    // Only the current key is watched, so a late answer for a day left
    // behind never lands here.
    final fresh = result.value;
    if (fresh != null) {
      _shown = fresh;
      _selection ??= OverviewSelection(today: fresh.today, chosen: fresh.date);
    }
    final shown = _shown;
    final selection = _selection;
    final failed = result.hasError && !result.isLoading;
    Widget error() =>
        _LoadError(onRetry: () => ref.invalidate(overviewProvider(key)));

    if (shown == null || selection == null) {
      return failed
          ? error()
          : const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WeekHeader(selection: selection, onGo: _go),
        _DayLine(selection: selection, onGo: _go),
        const SizedBox(height: 8),
        SizedBox(
          height: 2,
          child: result.isLoading
              ? const LinearProgressIndicator(
                  key: Key('overview-loading'),
                  minHeight: 2,
                )
              : null,
        ),
        const SizedBox(height: 8),
        if (failed)
          error()
        else
          _Content(
            overview: shown,
            selection: selection,
            clientId: widget.clientId,
            isCoach: widget.isCoach,
            actions: widget.actions,
            onPick: (day) => _go(selection.pick(day)),
          ),
      ],
    );
  }
}

/// ‹ Week of 7–13 Dec ›; › is off in today's week.
class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.selection, required this.onGo});

  final OverviewSelection selection;
  final ValueChanged<OverviewSelection> onGo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = selection;
    return Row(
      children: [
        IconButton(
          tooltip: l.overviewPreviousWeek,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onGo(s.previousWeek()),
        ),
        Expanded(
          child: Text(
            l.overviewWeekOf(_weekRange(context, s.weekStart)),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l.overviewNextWeek,
          icon: const Icon(Icons.chevron_right),
          onPressed: s.canGoForward ? () => onGo(s.nextWeek()) : null,
        ),
      ],
    );
  }
}

/// "7–13 Dec", or "30 Nov – 6 Dec" across months.
String _weekRange(BuildContext context, DateTime start) {
  final month = DateFormat.MMM(Localizations.localeOf(context).toString());
  final end = addDays(start, 6);
  return start.month == end.month
      ? '${start.day}–${end.day} ${month.format(end)}'
      : '${start.day} ${month.format(start)} – ${end.day} ${month.format(end)}';
}

/// "Wednesday, December 9", with "This week" when looking at another week.
class _DayLine extends StatelessWidget {
  const _DayLine({required this.selection, required this.onGo});

  final OverviewSelection selection;
  final ValueChanged<OverviewSelection> onGo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = selection;
    final locale = Localizations.localeOf(context).toString();
    return Row(
      children: [
        Expanded(
          child: Text(
            DateFormat.MMMMEEEEd(locale).format(s.chosen),
            style: Theme.of(context).textTheme.titleSmall?.muted,
          ),
        ),
        if (s.canGoForward)
          TextButton(
            onPressed: () =>
                onGo(OverviewSelection(today: s.today, chosen: s.today)),
            child: Text(l.overviewThisWeek),
          ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.overview,
    required this.selection,
    required this.clientId,
    required this.isCoach,
    required this.actions,
    required this.onPick,
  });

  final ClientOverview overview;
  final OverviewSelection selection;
  final String clientId;
  final bool isCoach;
  final OverviewWorkoutActions? actions;
  final ValueChanged<DateTime> onPick;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final tiles = [
      CaloriesTile(day: o.day),
      MacrosTile(day: o.day),
      WorkoutsWeekTile(week: o.week),
      WeightTile(
        weight: o.weight,
        onTap: () => context.go(
          isCoach ? Routes.coachClientProgress(clientId) : Routes.progress,
        ),
      ),
    ];
    final meals = OverviewMealsBlock(
      day: o.day,
      onOpenDay: () => context.go(
        isCoach
            ? Routes.coachClientMeals(clientId, date: o.date)
            : '${Routes.meals}?date=${isoDate(o.date)}',
      ),
    );
    final workouts = OverviewWorkoutsBlock(
      overview: o,
      clientId: clientId,
      isCoach: isCoach,
      actions: actions,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= overviewWideBreakpoint;
        final columns = wide ? 4 : (width >= _overviewTwoColumns ? 2 : 1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i += columns) ...[
              if (i > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var j = i;
                      j < i + columns && j < tiles.length;
                      j++
                    ) ...[
                      if (j > i) const SizedBox(width: _gap),
                      Expanded(child: tiles[j]),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: _gap),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: meals),
                  const SizedBox(width: _gap),
                  Expanded(child: workouts),
                ],
              )
            else ...[
              meals,
              const SizedBox(height: _gap),
              workouts,
            ],
            const SizedBox(height: _gap),
            AppCard(
              padding: const EdgeInsets.all(12),
              child: OverviewWeekChart(
                week: o.week,
                chosen: selection.chosen,
                today: selection.today,
                onPick: onPick,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Couldn't load the overview" with Retry.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        children: [
          Text(
            l.overviewLoadError,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
