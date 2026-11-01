import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/time.dart';
import '../../../client_profile/client_profile_repository.dart';
import '../../../client_profile/server_errors.dart';
import '../library/workout_list_query.dart';
import '../library/workouts_repository.dart';
import 'calendar_dates.dart';
import 'calendar_layout.dart';
import 'calendar_repository.dart';
import 'client_picker_field.dart';

/// Below this width the dialog fills the screen.
const _fullScreenBelow = 700.0;

/// Books a library workout for a client on a day. [clientId] presets the client
/// when that client is ACTIVE; [date] presets the day (default today). On
/// success the calendar is refreshed and a snackbar offers to open the booking;
/// returns the booking, or null when closed without booking.
Future<ScheduledWorkout?> showBookWorkoutDialog(
  BuildContext context, {
  String? clientId,
  DateTime? date,
  int? startMinute,
}) {
  final fullScreen = MediaQuery.sizeOf(context).width < _fullScreenBelow;
  final body = BookWorkoutDialog(
    clientId: clientId,
    date: date,
    startMinute: startMinute,
  );
  return showDialog<ScheduledWorkout>(
    context: context,
    builder: (_) => fullScreen
        ? Dialog.fullscreen(child: body)
        : Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: body,
            ),
          ),
  );
}

class BookWorkoutDialog extends ConsumerStatefulWidget {
  const BookWorkoutDialog({
    super.key,
    this.clientId,
    this.date,
    this.startMinute,
  });

  final String? clientId;
  final DateTime? date;

  /// Presets the start time (minutes since midnight) and turns the time on.
  final int? startMinute;

  @override
  ConsumerState<BookWorkoutDialog> createState() => _BookWorkoutDialogState();
}

class _BookWorkoutDialogState extends ConsumerState<BookWorkoutDialog> {
  static const _searchDelay = Duration(milliseconds: 300);

  final _search = TextEditingController();
  Timer? _debounce;
  late DateTime _date;
  int? _startMinute;
  var _duration = defaultDurationMinutes;
  ClientChoice? _client;
  WorkoutListItem? _workout;
  var _searchText = '';
  var _submitting = false;
  var _clientGone = false;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    _date = dateOnly(widget.date ?? ref.read(nowProvider)());
    _startMinute = widget.startMinute;
    final id = widget.clientId;
    if (id != null) unawaited(_presetClient(id));
  }

  /// The preset client is looked up by id and must be ACTIVE (can be written
  /// to); a paused, ended or unknown client gets no preset.
  Future<void> _presetClient(String id) async {
    try {
      final c = await ref.read(clientProfileRepositoryProvider).summary(id);
      if (!mounted || _client != null || !c.canWrite) return;
      setState(
        () => _client = (
          id: c.id,
          name: '${c.firstName} ${c.lastName}',
          status: ClientListStatus.active,
        ),
      );
    } on ApiError {
      // No preset; the coach picks a client.
    }
  }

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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: clampPickerDate(_date),
      firstDate: pickerFirstDate,
      lastDate: pickerLastDate,
    );
    if (picked != null && mounted) setState(() => _date = dateOnly(picked));
  }

  Future<void> _submit() async {
    final client = _client;
    final workout = _workout;
    if (_submitting || client == null || workout == null) return;
    final start = _startMinute;
    if (start != null && !endsByMidnight(start, _duration)) return;
    setState(() {
      _submitting = true;
      _error = null;
      _clientGone = false;
    });
    // Taken now: the dialog's context is gone once it is closed.
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context);
    try {
      final booked = await ref
          .read(calendarRepositoryProvider)
          .book(
            clientId: client.id,
            workoutId: workout.id,
            date: _date,
            startMinute: start,
            durationMinutes: start == null ? null : _duration,
          );
      container.invalidate(calendarEntriesProvider);
      navigator.pop(booked);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            start == null
                ? l.bookDone(
                    workout.name,
                    client.name,
                    DateFormat.yMMMEd(locale).format(_date),
                  )
                : l.bookDoneAt(
                    workout.name,
                    client.name,
                    DateFormat.yMMMEd(locale).format(_date),
                    formatHhMm(start),
                  ),
          ),
          action: SnackBarAction(
            label: l.bookOpen,
            onPressed: () => router.go(
              Routes.coachBooking(
                booked.id,
                back: router.routeInformationProvider.value.uri,
              ),
            ),
          ),
        ),
      );
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        if (e.code == 'CLIENT_NOT_FOUND') {
          _clientGone = true;
          _client = null;
        } else {
          _error = e;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = const ApiError(code: 'UNKNOWN');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final library = ref.watch(workoutListProvider(const WorkoutListQuery()));
    final emptyLibrary = library.value?.totalItems == 0;
    final start = _startMinute;
    final fitsDay = start == null || endsByMidnight(start, _duration);
    final canBook =
        _client != null && _workout != null && !_submitting && fitsDay;
    final serverErrors = ServerErrors();
    final error = _error;
    if (error != null) serverErrors.set(l, error, _timeFields);
    final VoidCallback? close = _submitting
        ? null
        : () => Navigator.of(context).pop();

    return PopScope(
      canPop: !_submitting,
      child: Padding(
        key: const Key('book-dialog'),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.calendarBook,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // The form scrolls so the buttons stay reachable on short screens.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.bookClient, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    ClientPickerField(
                      fieldKey: const Key('book-client'),
                      selectedId: _client?.id,
                      selectedName: _client?.name,
                      activeOnly: true,
                      onChanged: (c) => setState(() {
                        _client = c;
                        _clientGone = false;
                      }),
                    ),
                    if (_clientGone) _Problem(l.bookClientGone),
                    const SizedBox(height: 16),
                    Text(l.bookDate, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(DateFormat.yMMMEd(locale).format(_date)),
                    ),
                    const SizedBox(height: 8),
                    _BookTimeRow(
                      key: const Key('book-time-row'),
                      startMinute: _startMinute,
                      duration: _duration,
                      enabled: !_submitting,
                      error: [
                        if (!fitsDay) l.bookEndsAfterMidnight,
                        ?serverErrors.field(l, 'startTime'),
                        ?serverErrors.field(l, 'durationMinutes'),
                      ].firstOrNull,
                      onStartChanged: (m) => setState(() {
                        _startMinute = m;
                        _error = null;
                      }),
                      onDurationChanged: (d) => setState(() {
                        _duration = d;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 16),
                    Text(l.bookWorkout, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    if (emptyLibrary) ...[
                      Text(
                        l.bookEmptyLibrary,
                        style: const TextStyle(color: AppTokens.textMuted),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton(
                          onPressed: () {
                            final router = GoRouter.of(context);
                            Navigator.of(context).pop();
                            router.go(Routes.coachWorkoutNew);
                          },
                          child: Text(l.bookCreateWorkout),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _search,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: l.workoutsSearchHint,
                          prefixIcon: const Icon(Icons.search, size: 20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(height: 200, child: _workoutList(context)),
                    ],
                    if (serverErrors.banner != null)
                      _Problem(serverErrors.banner!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: close,
                  child: Text(
                    MaterialLocalizations.of(context).cancelButtonLabel,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: canBook ? _submit : null,
                  child: Text(l.bookSubmit),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _workoutList(BuildContext context) {
    final l = AppLocalizations.of(context);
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
            selected: _workout?.id == w.id,
            title: Text(w.name),
            subtitle: Text(l.workoutExerciseCount(w.exerciseCount)),
            onTap: () => setState(() => _workout = w),
          ),
      ],
    );
  }
}

const _timeFields = {'startTime', 'durationMinutes'};
const _defaultStartMinute = 18 * 60;

/// "Set a time" switch with, when on, a start-time button and a duration
/// dropdown. Self-contained: state lives in the owner.
class _BookTimeRow extends StatelessWidget {
  const _BookTimeRow({
    super.key,
    required this.startMinute,
    required this.duration,
    required this.enabled,
    required this.error,
    required this.onStartChanged,
    required this.onDurationChanged,
  });

  final int? startMinute;
  final int duration;
  final bool enabled;
  final String? error;
  final ValueChanged<int?> onStartChanged;
  final ValueChanged<int> onDurationChanged;

  Future<void> _pick(BuildContext context) async {
    final initial = startMinute ?? _defaultStartMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) onStartChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final start = startMinute;
    final choices = durationChoices.contains(duration)
        ? durationChoices
        : [...durationChoices, duration];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.bookSetTime),
          value: start != null,
          onChanged: enabled
              ? (on) => onStartChanged(on ? _defaultStartMinute : null)
              : null,
        ),
        if (start != null)
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.bookStartTime,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              OutlinedButton.icon(
                key: const Key('book-start-time'),
                onPressed: enabled ? () => _pick(context) : null,
                icon: const Icon(Icons.schedule, size: 18),
                label: Text(formatHhMm(start)),
              ),
              Text(
                l.bookDuration,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              DropdownButton<int>(
                key: const Key('book-duration'),
                value: duration,
                onChanged: enabled ? (d) => onDurationChanged(d!) : null,
                items: [
                  for (final n in choices)
                    DropdownMenuItem(
                      value: n,
                      child: Text(l.bookDurationMinutes(n)),
                    ),
                ],
              ),
            ],
          ),
        if (error != null) _Problem(error!),
      ],
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
