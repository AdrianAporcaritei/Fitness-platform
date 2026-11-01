import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../client_profile/client_profile_repository.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/time.dart';
import '../workouts_tabs.dart';
import 'calendar_dates.dart';
import 'calendar_month_view.dart';
import 'calendar_hour_grid.dart';
import 'calendar_query.dart';
import 'book_workout_dialog.dart';
import 'calendar_repository.dart';
import 'client_picker_field.dart';

/// Below this width the page uses phone gutters.
const _narrowBreakpoint = 600.0;

/// The coach's workout calendar, week or month; what it shows is kept in the
/// URL ([query]).
class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key, required this.query});

  final CalendarQuery query;

  String _label(String locale) {
    if (query.view == CalendarView.month) {
      return DateFormat.yMMMM(locale).format(query.date);
    }
    final days = weekDays(query.date);
    return '${DateFormat.MMMd(locale).format(days.first)} – '
        '${DateFormat.yMMMd(locale).format(days.last)}';
  }

  Widget _view(BuildContext context, WidgetRef ref, List<CalendarEntry> all) {
    final today = dateOnly(ref.read(nowProvider)());
    final byDay = groupByDay(all);
    void open(CalendarEntry e) =>
        context.go(Routes.coachBooking(e.id, back: query.toUri()));
    void dayTap(DateTime day, [int? startMinute]) => unawaited(
      showBookWorkoutDialog(
        context,
        clientId: query.clientId,
        date: day,
        startMinute: startMinute,
      ),
    );
    return switch (query.view) {
      CalendarView.week => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= calendarWideBreakpoint;
          final grid = CalendarHourGrid(
            days: wide ? weekDays(query.date) : [query.date],
            byDay: byDay,
            today: today,
            now: ref.read(nowProvider)(),
            onOpen: open,
            onSlotTap: dayTap,
          );
          if (wide) return grid;
          return Column(
            children: [
              _DayStepper(query: query, today: today),
              const SizedBox(height: 8),
              grid,
            ],
          );
        },
      ),
      CalendarView.month => CalendarMonthView(
        month: query.date,
        grid: monthGrid(query.date),
        byDay: byDay,
        today: today,
        onOpen: open,
        onShowDay: (day) => context.go(
          CalendarQuery(date: day, clientId: query.clientId).toUri().toString(),
        ),
        onDayTap: dayTap,
      ),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final args = (range: query.range, clientId: query.clientId);
    final result = ref.watch(calendarEntriesProvider(args));
    final entries = result.value;

    void go(CalendarQuery q) => context.go(q.toUri().toString());

    // The filtered client's name; a client that no longer exists is dropped
    // from the URL.
    final filterId = query.clientId;
    String? clientName;
    if (filterId != null) {
      ref.listen(clientSummaryProvider(filterId), (_, next) {
        final e = next.error;
        if (e is ApiError && e.status == 404) go(query.withClient(null));
      });
      final c = ref.watch(clientSummaryProvider(filterId)).value;
      if (c != null) clientName = '${c.firstName} ${c.lastName}';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < _narrowBreakpoint ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            const WorkoutsTabs(location: Routes.coachCalendar),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton(
                  tooltip: l.calendarPrevious,
                  onPressed: () => go(query.previous()),
                  icon: const Icon(Icons.chevron_left),
                ),
                OutlinedButton(
                  onPressed: () => go(
                    CalendarQuery(
                      view: query.view,
                      date: dateOnly(ref.read(nowProvider)()),
                      clientId: query.clientId,
                    ),
                  ),
                  child: Text(l.calendarToday),
                ),
                IconButton(
                  tooltip: l.calendarNext,
                  onPressed: () => go(query.next()),
                  icon: const Icon(Icons.chevron_right),
                ),
                Text(
                  _label(locale),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                SegmentedButton<CalendarView>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: CalendarView.week,
                      label: Text(l.calendarWeek),
                    ),
                    ButtonSegment(
                      value: CalendarView.month,
                      label: Text(l.calendarMonth),
                    ),
                  ],
                  selected: {query.view},
                  onSelectionChanged: (s) => go(
                    CalendarQuery(
                      view: s.first,
                      date: query.date,
                      clientId: query.clientId,
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: ClientPickerField(
                    fieldKey: const Key('calendar-client-filter'),
                    selectedId: query.clientId,
                    selectedName: clientName,
                    activeOnly: false,
                    allLabel: l.calendarAllClients,
                    onChanged: (c) => go(query.withClient(c?.id)),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => unawaited(
                    showBookWorkoutDialog(context, clientId: query.clientId),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l.calendarBook),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (result.hasError && !result.isLoading)
              _LoadError(onRetry: () => ref.invalidate(calendarEntriesProvider))
            else if (entries != null) ...[
              if (entries.isEmpty)
                _EmptyHint(
                  noClients: ref.watch(hasActiveClientsProvider).value == false,
                ),
              _view(context, ref, entries),
            ] else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }
}

/// Narrow week view: the shown day with arrows to its neighbours.
class _DayStepper extends StatelessWidget {
  const _DayStepper({required this.query, required this.today});

  final CalendarQuery query;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    void go(int n) => context.go(
      CalendarQuery(
        view: CalendarView.week,
        date: addDays(query.date, n),
        clientId: query.clientId,
      ).toUri().toString(),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: l.calendarPreviousDay,
          onPressed: () => go(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          DateFormat.MMMEd(locale).format(query.date),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: query.date == today ? AppTokens.accent : null,
          ),
        ),
        IconButton(
          tooltip: l.calendarNextDay,
          onPressed: () => go(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// Shown above the grid when the range has no bookings.
class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.noClients});

  final bool noClients;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            noClients ? l.calendarNoClients : l.calendarEmptyHint,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppTokens.textMuted),
          ),
          if (noClients)
            OutlinedButton(
              onPressed: () => context.go(Routes.coachClients),
              child: Text(l.navClients),
            ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        border: Border.all(color: AppTokens.border),
        borderRadius: BorderRadius.circular(AppTokens.radius),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: AppTokens.textSubtle,
          ),
          const SizedBox(height: 12),
          Text(
            l.calendarLoadError,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
