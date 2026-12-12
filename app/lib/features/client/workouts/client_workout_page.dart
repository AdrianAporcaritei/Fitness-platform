import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time.dart';
import '../../../core/ui/app_snack.dart';
import '../../../core/widgets/notice_banner.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';
import '../../coach/workouts/list_page_parts.dart';
import '../../workout_results/workout_results.dart';
import '../../workout_results/workout_results_view.dart';
import '../client_workouts_repository.dart';
import 'client_exercise_card.dart';
import 'finish_dialog.dart';
import 'rate_dialog.dart';
import 'set_log_row.dart';
import 'skip_dialog.dart';
import '../../overview/overview_repository.dart';

/// One of the client's workouts, by status: PLANNED is a preview (Start and
/// Skip when allowed), IN_PROGRESS the logging view, COMPLETED / SKIPPED the
/// results (Rate when there are no stars yet).
class ClientWorkoutPage extends ConsumerStatefulWidget {
  const ClientWorkoutPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ClientWorkoutPage> createState() => _ClientWorkoutPageState();
}

class _ClientWorkoutPageState extends ConsumerState<ClientWorkoutPage> {
  /// The server's latest answer for this workout: the provider's value,
  /// replaced by action responses (start, cancel, each saved set). After
  /// `start` this is the start response, never the preview's set ids.
  ClientWorkoutResponse? _workout;
  bool _busy = false;

  ClientWorkoutsRepository get _repo =>
      ref.read(clientWorkoutsRepositoryProvider);

  void _showError(ApiError e) {
    final l = AppLocalizations.of(context);
    showAppSnack(context, errorMessage(l, e), kind: SnackKind.error);
  }

  void _invalidateLists() => ref
    ..invalidate(clientTodayProvider)
    ..invalidate(overviewProvider)
    ..invalidate(clientUpcomingProvider)
    ..invalidate(clientHistoryProvider);

  /// Runs a status change whose response becomes the page's workout.
  Future<void> _act(Future<ClientWorkoutResponse> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final next = await action();
      if (!mounted) return;
      setState(() => _workout = next);
      _invalidateLists();
    } on ApiError catch (e) {
      if (mounted) _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _dialog(Future<void> Function() open) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await open();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _logSet(String setId, LogSetRequest request) async {
    try {
      final saved = await _repo.logSet(widget.id, setId, request);
      if (!mounted) return true;
      final base =
          _workout ?? ref.read(clientWorkoutProvider(widget.id)).requireValue;
      setState(() => _workout = _withSet(base, saved));
      ref
        ..invalidate(clientTodayProvider)
        ..invalidate(overviewProvider);
      return true;
    } on ApiError catch (e) {
      if (mounted) _showError(e);
      return false;
    }
  }

  static ClientWorkoutResponse _withSet(
    ClientWorkoutResponse w,
    ClientWorkoutSetResponse saved,
  ) {
    final exercises = [
      for (final e in w.exercises)
        e.copyWith(
          sets: [for (final s in e.sets) s.id == saved.id ? saved : s],
        ),
    ];
    return w.copyWith(
      exercises: exercises,
      doneSetCount: _doneCount(exercises),
    );
  }

  static int _doneCount(List<ClientWorkoutExerciseResponse> exercises) =>
      exercises.fold(0, (n, e) => n + e.sets.where((s) => s.done).length);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final provider = clientWorkoutProvider(widget.id);
    // A refreshed server answer (e.g. after finish or skip) replaces ours.
    ref.listen(provider, (_, next) {
      if (next is AsyncData<ClientWorkoutResponse>) {
        setState(() => _workout = next.value);
      }
    });
    final result = ref.watch(provider);
    final w = _workout ?? result.value;
    if (w == null) {
      return result.hasError
          ? ListMessage(
              icon: Icons.error_outline,
              title: switch (result.error) {
                final ApiError e => errorMessage(l, e),
                _ => l.error_UNKNOWN,
              },
              action: OutlinedButton(
                onPressed: () => ref.invalidate(provider),
                child: Text(l.retry),
              ),
            )
          : const ListCentered(child: CircularProgressIndicator());
    }
    final (children, bottom) = switch (w.status) {
      WorkoutStatus.inProgress => (_logging(l, w), _finishBar(l, w)),
      WorkoutStatus.completed ||
      WorkoutStatus.skipped => (_results(l, w), null),
      _ => (_preview(l, w), null),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < listNarrowBreakpoint
            ? 16.0
            : 32.0;
        Widget centered(Widget child) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: child,
          ),
        );
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
                children: [for (final c in children) centered(c)],
              ),
            ),
            if (bottom != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppTokens.surface,
                  border: Border(top: BorderSide(color: AppTokens.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: gutter,
                      vertical: 12,
                    ),
                    child: centered(bottom),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _header(
    AppLocalizations l,
    ClientWorkoutResponse w, {
    Widget? trailing,
  }) {
    final locale = Localizations.localeOf(context).toString();
    final details = [
      DateFormat.yMMMEd(locale).format(w.scheduledDate),
      if (w.startTime != null) w.startTime!,
      if (w.planName != null) w.planName!,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: Theme.of(context).textTheme.bodyMedium?.muted,
                ),
                if (w.description case final d? when d.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(d),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _notActive(AppLocalizations l) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: NoticeBanner(l.clientNotActiveBanner),
  );

  Widget _card(ClientExerciseCard card) =>
      Padding(padding: const EdgeInsets.only(bottom: 10), child: card);

  List<Widget> _preview(AppLocalizations l, ClientWorkoutResponse w) {
    final today = dateOnly(ref.read(nowProvider)());
    final future = dateOnly(w.scheduledDate).isAfter(today);
    return [
      _header(l, w),
      if (!w.canAct)
        _notActive(l)
      else if (future)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            l.clientFutureWorkout,
            style: Theme.of(context).textTheme.bodyMedium!.muted,
          ),
        )
      else
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: _busy ? null : () => _act(() => _repo.start(w.id)),
                child: Text(l.clientStart),
              ),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _dialog(() => showSkipDialog(context, ref, w.id)),
                child: Text(l.clientSkip),
              ),
            ],
          ),
        ),
      for (final e in w.exercises)
        _card(
          ClientExerciseCard(
            exercise: e,
            children: [for (final s in e.sets) PlannedSetRow(set: s)],
          ),
        ),
    ];
  }

  List<Widget> _logging(AppLocalizations l, ClientWorkoutResponse w) {
    final done = _doneCount(w.exercises);
    final total = w.exercises.fold(0, (n, e) => n + e.sets.length);
    return [
      _header(
        l,
        w,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 8),
              child: Text(
                '$done/$total',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppTokens.accent),
              ),
            ),
            // Cancelling is only possible while nothing is ticked.
            if (w.canAct && done == 0)
              PopupMenuButton<void>(
                icon: const Icon(Icons.more_vert),
                enabled: !_busy,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: () => _act(() => _repo.cancel(w.id)),
                    child: Text(l.clientCancelWorkout),
                  ),
                ],
              ),
          ],
        ),
      ),
      if (!w.canAct) _notActive(l),
      for (final e in w.exercises)
        _card(
          ClientExerciseCard(
            exercise: e,
            children: [
              const SetLogHeader(),
              for (final s in e.sets)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SetLogRow(
                    key: ValueKey(s.id),
                    set: s,
                    enabled: w.canAct,
                    onLog: (request) => _logSet(s.id, request),
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  Widget? _finishBar(AppLocalizations l, ClientWorkoutResponse w) {
    if (!w.canAct) return null;
    return FilledButton(
      onPressed: _busy
          ? null
          : () => _dialog(() => showFinishDialog(context, ref, w)),
      child: Text(l.clientFinish),
    );
  }

  List<Widget> _results(AppLocalizations l, ClientWorkoutResponse w) {
    final canRate =
        w.canAct && w.status == WorkoutStatus.completed && w.rating == null;
    return [
      _header(l, w),
      if (canRate)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _dialog(() => showRateDialog(context, ref, w.id)),
              child: Text(l.clientRate),
            ),
          ),
        ),
      WorkoutResultsView(results: WorkoutResults.fromClient(w)),
    ];
  }
}
