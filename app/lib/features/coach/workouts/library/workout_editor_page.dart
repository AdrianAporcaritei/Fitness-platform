import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/generated/export.dart';
import '../../../../core/auth/auth_controller.dart';
import '../../../../core/errors/api_error.dart';
import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/router.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/web/leave_warning.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../workout_results/workout_results.dart';
import '../../../workout_results/workout_results_view.dart';
import '../calendar/booking_header.dart';
import '../calendar/calendar_dates.dart';
import '../calendar/calendar_layout.dart';
import '../calendar/calendar_repository.dart';
import '../plans/plan_days.dart';
import '../plans/plans_repository.dart';
import '../workouts_tabs.dart';
import 'draft_text_field.dart';
import 'editor_target.dart';
import 'exercise_card.dart';
import 'exercise_picker.dart';
import 'unsaved_changes.dart';
import 'workout_draft.dart';
import 'workout_editor_bars.dart';
import 'workout_field_paths.dart';
import 'workouts_repository.dart';

/// Below this width the page uses phone gutters and icon-only header actions.
const _narrowBreakpoint = 600.0;

/// From this width the exercise library panel sits on the right.
const _wideBreakpoint = 1000.0;

/// Builds every card (a workout has at most 30), so an error on any field can
/// be scrolled into view.
const _cacheExtent = ScrollCacheExtent.pixels(100000);

Workout _asWorkout(PlanWorkout p) => Workout(
  id: p.id,
  name: p.name,
  description: p.description,
  exercises: p.exercises,
  createdAt: p.createdAt,
  updatedAt: p.updatedAt,
);

/// Full-page workout editor for a [LibraryTarget] (create when its id is
/// null, or edit a library workout) or a [BookingTarget] (edit, move or delete
/// a client's booking; read-only once completed or while the client is
/// paused).
class WorkoutEditorPage extends ConsumerStatefulWidget {
  const WorkoutEditorPage({super.key, required this.target});

  final EditorTarget target;

  @override
  ConsumerState<WorkoutEditorPage> createState() => _WorkoutEditorPageState();
}

class _WorkoutEditorPageState extends ConsumerState<WorkoutEditorPage> {
  /// The edited workout; null until an existing workout has loaded.
  WorkoutDraft? _draft;

  /// The draft as last loaded or saved (for "changed since load").
  WorkoutDraft? _loaded;

  /// Booking mode: the booking's client, status and relationship, as last
  /// loaded or saved.
  ScheduledWorkout? _booking;

  /// Booking mode: the plan of a plan workout, when it has loaded.
  WorkoutPlan? _plan;

  /// The loaded plan workout (for the header line).
  PlanWorkout? _planWorkout;

  /// Booking mode: the last [scheduledWorkoutProvider] value taken in.
  ScheduledWorkout? _seen;

  /// Booking mode: the date being edited and as last loaded or saved.
  DateTime? _date;
  DateTime? _loadedDate;

  /// Booking mode: the time being edited and as last loaded or saved (null:
  /// "Any time").
  BookingTimeValue? _time;
  BookingTimeValue? _loadedTime;

  /// Booking mode: replace the draft with the next load (after a 409).
  bool _resync = false;

  bool _saving = false;

  /// Edits were left in [carriedEditProvider] for the saved workout's editor.
  bool _handedOver = false;

  /// A delete or duplicate is running.
  bool _busy = false;

  /// Field path (server paths) to error code, from the last save attempt.
  Map<String, String> _errors = const {};
  final _keys = <String, GlobalKey>{};

  /// Kept from [initState]: `ref` cannot be used in [dispose].
  late final UnsavedChanges _unsaved;

  @override
  void initState() {
    super.initState();
    _unsaved = ref.read(unsavedChangesProvider.notifier);
    _reset();
  }

  @override
  void dispose() {
    // A provider cannot change while the tree is being finalized: drop the
    // browser warning now and clear the flag right after.
    setLeaveWarning(false);
    // After handing edits over, the next editor owns the flag.
    if (!_handedOver) {
      final unsaved = _unsaved;
      Future.microtask(() => unsaved.set(false));
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(WorkoutEditorPage old) {
    super.didUpdateWidget(old);
    // The router keeps this state when only the id changes (e.g. after
    // Duplicate): start over with the other workout.
    final changed =
        old.target.id != widget.target.id ||
        old.target.runtimeType != widget.target.runtimeType;
    if (changed) _reset();
  }

  void _reset() {
    _booking = _seen = _date = _loadedDate = null;
    _time = _loadedTime = null;
    _resync = false;
    switch (widget.target) {
      case LibraryTarget(:final id):
        final carry = ref.read(carriedEditProvider).take(id);
        if (carry != null) {
          _draft = carry.draft;
          _loaded = carry.loaded;
        } else {
          _draft = _loaded = id == null ? WorkoutDraft.empty() : null;
        }
      case BookingTarget() || PlanTarget():
        _draft = _loaded = null;
    }
    _planWorkout = null;
    _plan = null;
    _errors = const {};
    _keys.clear();
  }

  bool get _locked => _saving || _busy;

  /// A booking that cannot change (the client started it, or is paused) or a
  /// plan workout the client started.
  bool get _readOnly {
    final booking = _booking;
    if (booking != null) return bookingReadOnly(booking, plan: _plan);
    return _results != null;
  }

  /// What the client did, for a booking or plan workout that is not `PLANNED`
  /// any more; null while the coach can still edit it.
  WorkoutResults? get _results {
    final booking = _booking;
    if (booking != null) {
      return bookingReadOnlyReasonKind(booking, _plan) == BookingLock.notPlanned
          ? WorkoutResults.fromScheduled(booking)
          : null;
    }
    final plan = _planWorkout;
    return plan == null || plan.status == WorkoutStatus.planned
        ? null
        : WorkoutResults.fromPlan(plan);
  }

  // -------------------------------------------------------- unsaved changes

  /// The draft (or a booking's date or time) differs from what was loaded or
  /// last saved. Never true for a read-only booking.
  bool get _changed {
    if (_readOnly) return false;
    final draft = _draft;
    final loaded = _loaded;
    return (draft != null && loaded != null && !draft.sameContentAs(loaded)) ||
        _date != _loadedDate ||
        _time != _loadedTime;
  }

  /// Reports [_changed] to [unsavedChangesProvider] (and so to the leave
  /// guards) after this frame; a provider cannot change during build.
  void _reportChanges() {
    if (_changed == ref.read(unsavedChangesProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _changed != ref.read(unsavedChangesProvider)) {
        _unsaved.set(_changed);
      }
    });
  }

  /// Before leaving on purpose (after save, delete or duplicate): nothing
  /// counts as unsaved any more, so the route's `onExit` does not ask.
  void _leaveClean() {
    _loaded = _draft;
    _loadedDate = _date;
    _loadedTime = _time;
    _unsaved.set(false);
  }

  // ---------------------------------------------------------------- editing

  void _edit(WorkoutDraft Function(WorkoutDraft) op) {
    final old = _draft;
    if (old == null) return;
    final next = op(old);
    if (next == old) return;
    setState(() {
      _draft = next;
      _errors = errorsAfterEdit(_errors, old, next);
    });
  }

  void _add(ExerciseListItem item) => _edit((d) => d.addExercise(item));

  bool get _canAdd => (_draft?.exercises.length ?? 0) < maxDraftExercises;

  /// Below the wide breakpoint: the picker in a full-screen sheet that stays
  /// open for several adds.
  Future<void> _openPicker() {
    final l = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
          child: ExercisePicker(
            key: const ValueKey('exercise-picker'),
            canAdd: _canAdd,
            status: l.workoutExercisesAdded(_draft?.exercises.length ?? 0),
            onClose: () => Navigator.of(sheetContext).pop(),
            onAdd: (item) {
              _add(item);
              setSheetState(() {});
            },
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- errors

  /// Key of the widget showing [path]. Exercise paths are keyed by the
  /// exercise's local key so a key stays with its card when cards move.
  GlobalKey _fieldKey(String path) {
    final draft = _draft;
    final i = exerciseIndexOf(path);
    var id = path;
    if (draft != null && i != null) {
      if (i < draft.exercises.length) {
        id = path.replaceFirst('exercises[$i]', draft.exercises[i].key);
      }
    }
    return _keys.putIfAbsent(id, GlobalKey.new);
  }

  /// Shows [errors] on their fields (expanding folded cards that hold one)
  /// and scrolls the first into view.
  void _showErrors(Map<String, String> errors) {
    final draft = _draft!;
    final folded = <int>{
      for (final path in errors.keys)
        if (exerciseIndexOf(path) case final i?
            when i < draft.exercises.length && draft.exercises[i].collapsed)
          i,
    };
    setState(() {
      _errors = errors;
      _draft = folded.fold<WorkoutDraft>(draft, (d, i) => d.toggleCollapsed(i));
    });
    final paths = errors.keys.toList()..sort(compareFieldPaths);
    if (paths.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = paths.first;
      final i = exerciseIndexOf(first);
      // Paths without a field of their own (e.g. `exerciseId`) use the card.
      final target =
          _fieldKey(first).currentContext ??
          (i == null ? null : _fieldKey('exercises[$i]').currentContext);
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.2,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  // ----------------------------------------------------------------- actions

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null || _locked || _readOnly) return;
    final local = draft.localErrors();
    if (local.isNotEmpty) {
      _showErrors(local);
      return;
    }
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _errors = const {};
    });
    final target = widget.target;
    try {
      switch (target) {
        case LibraryTarget(:final id):
          await _saveWorkout(id, draft, l, messenger);
        case BookingTarget():
          await _saveBooking(target, draft, l, messenger);
        case PlanTarget():
          await _savePlanWorkout(target, draft, l, messenger);
      }
    } on ApiError catch (e) {
      if (!mounted) return;
      if (target is BookingTarget && _bookingFailed(target, e, l, messenger)) {
        return;
      }
      final current = _draft!;
      final shown = {
        for (final f in e.fieldErrors)
          if (isShownPath(current, f.field)) f.field: f.code,
      };
      final hidden = [
        for (final f in e.fieldErrors)
          if (!isShownPath(current, f.field)) f.code,
      ];
      if (shown.isNotEmpty) _showErrors(shown);
      // An error with no field on screen must not be lost.
      if (hidden.isNotEmpty) {
        _snack(messenger, fieldErrorMessage(l, hidden.first));
      } else if (e.fieldErrors.isEmpty) {
        _snack(messenger, errorMessage(l, e));
      }
    } catch (_) {
      if (mounted) {
        _snack(messenger, errorMessage(l, const ApiError(code: 'UNKNOWN')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Creates ([id] null) or updates a library workout.
  Future<void> _saveWorkout(
    String? id,
    WorkoutDraft draft,
    AppLocalizations l,
    ScaffoldMessengerState messenger,
  ) async {
    final repo = ref.read(workoutsRepositoryProvider);
    final body = draft.toRequest();
    final saved = id == null
        ? await repo.create(body)
        : await repo.update(id, body);
    if (!mounted) return;
    ref.invalidate(workoutListProvider);
    _snack(messenger, l.workoutSaved);
    if (id == null) {
      if (_draft == draft) {
        // The reload of the new id starts clean too (loaded == draft).
        _leaveClean();
      } else {
        // Edits typed during the request stay, and count as unsaved on the
        // workout's own page; this save itself must not ask on the way.
        _unsaved.set(false);
        _handedOver = true;
        ref
            .read(carriedEditProvider)
            .put(
              saved.id,
              _draft!,
              _keepCollapsed(WorkoutDraft.fromWorkout(saved), draft),
            );
      }
      context.go(Routes.coachWorkout(saved.id));
      return;
    }
    ref.invalidate(workoutProvider(id));
    final reloaded = _keepCollapsed(WorkoutDraft.fromWorkout(saved), draft);
    setState(() {
      _loaded = reloaded;
      // Edits typed while saving stay; otherwise show what was stored.
      if (_draft == draft) _draft = reloaded;
    });
  }

  /// Saves a plan's workout copy, refreshes the plan and returns to it.
  Future<void> _savePlanWorkout(
    PlanTarget target,
    WorkoutDraft draft,
    AppLocalizations l,
    ScaffoldMessengerState messenger,
  ) async {
    await ref
        .read(plansRepositoryProvider)
        .updateWorkout(target.planId, target.id, draft.toRequest());
    if (!mounted) return;
    ref
      ..invalidate(planProvider(target.planId))
      ..invalidate(
        planWorkoutProvider((planId: target.planId, workoutId: target.id)),
      );
    _snack(messenger, l.workoutSaved);
    // Saving leaves the editor for the plan page without the unsaved prompt.
    _leaveClean();
    context.go(Routes.coachPlan(target.planId));
  }

  /// [next] with the folded cards of [previous] (same positions).
  static WorkoutDraft _keepCollapsed(WorkoutDraft next, WorkoutDraft previous) {
    var d = next;
    final n = d.exercises.length;
    if (n != previous.exercises.length) return d;
    for (var i = 0; i < n; i++) {
      if (previous.exercises[i].collapsed) d = d.toggleCollapsed(i);
    }
    return d;
  }

  Future<void> _delete(String id) async {
    final l = AppLocalizations.of(context);
    final name = _loaded?.name ?? '';
    final confirmed = await showConfirmDialog(
      context,
      title: l.workoutDeleteConfirmTitle,
      body: l.workoutDeleteConfirmBody(name),
      confirmLabel: l.workoutDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _runAction((messenger) async {
      await ref.read(workoutsRepositoryProvider).delete(id);
      if (!mounted) return;
      ref.invalidate(workoutListProvider);
      _snack(messenger, l.workoutDeleted);
      _leaveClean();
      context.go(Routes.coachWorkoutLibrary);
    });
  }

  /// Copies the saved workout; with unsaved changes asks to discard first.
  Future<void> _duplicate(String id) async {
    if (_locked) return;
    final l = AppLocalizations.of(context);
    if (!await confirmLeave(context) || !mounted) return;
    await _runAction((messenger) async {
      final copy = await ref.read(workoutsRepositoryProvider).duplicate(id);
      if (!mounted) return;
      ref.invalidate(workoutListProvider);
      _snack(messenger, l.workoutDuplicated);
      _leaveClean();
      context.go(Routes.coachWorkout(copy.id));
    });
  }

  /// Runs Delete or Duplicate (one at a time) and reports a failure.
  Future<void> _runAction(
    Future<void> Function(ScaffoldMessengerState messenger) action,
  ) async {
    if (_locked) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action(messenger);
    } on ApiError catch (e) {
      _snack(messenger, errorMessage(l, e));
    } catch (_) {
      _snack(messenger, errorMessage(l, const ApiError(code: 'UNKNOWN')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _back() => context.go(switch (widget.target) {
    LibraryTarget() => Routes.coachWorkoutLibrary,
    BookingTarget(:final back) => back.toString(),
    PlanTarget(:final planId) => Routes.coachPlan(planId),
  });

  // ---------------------------------------------------------------- booking

  /// Takes in a newly loaded booking: its client and status always, its
  /// content, date and time on the first load and after a 409 (later reloads,
  /// e.g. after a save, keep the draft).
  void _takeBooking(ScheduledWorkout? value) {
    if (value == null || identical(value, _seen)) return;
    _seen = _booking = value;
    if (_draft != null && !_resync) return;
    _resync = false;
    _draft = _loaded = WorkoutDraft.fromWorkout(bookingWorkout(value));
    _date = _loadedDate = dateOnly(value.scheduledDate);
    _time = _loadedTime = bookingTime(value);
    _errors = const {};
  }

  void _setDate(DateTime date) => setState(() {
    _date = date;
    _errors = {
      for (final e in _errors.entries)
        if (e.key != 'scheduledDate') e.key: e.value,
    };
  });

  void _setTime(BookingTimeValue? time) => setState(() => _time = time);

  /// Saves the booking: content, date and time (no time: both null).
  Future<void> _saveBooking(
    BookingTarget target,
    WorkoutDraft draft,
    AppLocalizations l,
    ScaffoldMessengerState messenger,
  ) async {
    final date = _date!;
    final time = _time;
    final body = draft.toRequest();
    final saved = await ref
        .read(calendarRepositoryProvider)
        .update(
          target.id,
          ScheduledWorkoutRequest(
            name: body.name,
            description: body.description,
            exercises: body.exercises,
            scheduledDate: date,
            startTime: time == null ? null : formatHhMm(time.start),
            durationMinutes: time?.duration,
          ),
        );
    if (!mounted) return;
    ref
      ..invalidate(scheduledWorkoutProvider(target.id))
      ..invalidate(calendarEntriesProvider);
    _snack(messenger, l.workoutSaved);
    final reloaded = _keepCollapsed(
      WorkoutDraft.fromWorkout(bookingWorkout(saved)),
      draft,
    );
    final savedDate = dateOnly(saved.scheduledDate);
    final savedTime = bookingTime(saved);
    setState(() {
      _booking = saved;
      _loaded = reloaded;
      _loadedDate = savedDate;
      _loadedTime = savedTime;
      // Edits made while saving stay; otherwise show what was stored.
      if (_draft == draft) _draft = reloaded;
      if (_date == date) _date = savedDate;
      if (_time == time) _time = savedTime;
    });
  }

  /// Handles the booking-only failures of a save or delete: started or
  /// finished meanwhile (reload, now read-only) or gone (back to the calendar).
  bool _bookingFailed(
    BookingTarget target,
    ApiError e,
    AppLocalizations l,
    ScaffoldMessengerState messenger,
  ) {
    if (e.code == 'PLAN_ENDED' || e.code == 'WORKOUT_NOT_PLANNED') {
      _snack(messenger, errorMessage(l, e));
      _resync = true;
      ref.invalidate(scheduledWorkoutProvider(target.id));
      final planId = _booking?.planId;
      if (planId != null) ref.invalidate(planProvider(planId));
      return true;
    }
    if (e.code == 'PLAN_DAY_FULL') {
      _showErrors({'scheduledDate': 'PLAN_DAY_FULL'});
      return true;
    }
    if (e.status == 404) {
      _snack(messenger, l.bookingGone);
      _leaveClean();
      context.go(target.back.toString());
      return true;
    }
    return false;
  }

  Future<void> _deleteBooking(BookingTarget target) async {
    final booking = _booking;
    final date = _loadedDate;
    if (booking == null || date == null || _locked) return;
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.bookingDelete,
      body: l.bookingDeleteConfirm(
        _loaded?.name ?? booking.name,
        '${booking.clientFirstName} ${booking.clientLastName}',
        bookingDateLabel(context, date),
      ),
      confirmLabel: l.bookingDelete,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _runAction((messenger) async {
      try {
        await ref.read(calendarRepositoryProvider).delete(target.id);
      } on ApiError catch (e) {
        if (mounted && _bookingFailed(target, e, l, messenger)) return;
        rethrow;
      }
      if (!mounted) return;
      ref.invalidate(calendarEntriesProvider);
      _snack(messenger, l.bookingDeleted);
      _leaveClean();
      context.go(target.back.toString());
    });
  }

  /// The plan workout's back bar and its "{plan} · {day}" line.
  List<Widget> _planHeader(
    WorkoutDraft draft, {
    required bool narrow,
    required double gutter,
  }) {
    final l = AppLocalizations.of(context);
    final plan = _planWorkout;
    final locale = Localizations.localeOf(context).languageCode;
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(gutter - 8, 8, gutter, 0),
        child: EditorHeader(
          title: draft.name.trim(),
          narrow: narrow,
          existing: false,
          backTooltip: l.planBackToPlan,
          onBack: _back,
          onDuplicate: null,
          onDelete: null,
          onSave: _locked || _readOnly ? null : _save,
        ),
      ),
      if (plan != null)
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
          child: Text(
            '${plan.planName} · ${planDayLabel(l, locale, plan.dayIndex)}',
            style: const TextStyle(color: AppTokens.textSubtle),
          ),
        ),
    ];
  }

  /// The booking's back bar, client, date and time, and why it is read-only.
  List<Widget> _bookingHeader(
    BookingTarget target,
    WorkoutDraft draft, {
    required bool narrow,
    required double gutter,
  }) {
    final booking = _booking!;
    final reason = bookingReadOnlyReason(
      AppLocalizations.of(context),
      booking,
      plan: _plan,
    );
    final editable = reason == null;
    final name = draft.name.trim();
    final auth = ref.watch(authControllerProvider);
    final planId = booking.planId;
    final dayIndex = booking.dayIndex;
    final planStart = dayIndex == null
        ? null
        : addDays(dateOnly(booking.scheduledDate), -dayIndex);
    final dateCode = _errors['scheduledDate'];
    final clientZone = booking.clientTimezone;
    final clientTimezoneNote =
        auth is SignedIn && auth.user.timezone != clientZone
        ? clientZone
        : null;
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(gutter - 8, 8, gutter, 0),
        child: BookingEditorBar(
          title: name.isEmpty ? booking.name : name,
          narrow: narrow,
          editable: editable,
          onBack: _back,
          onDelete: _locked ? null : () => _deleteBooking(target),
          onSave: _locked ? null : _save,
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
        child: BookingHeader(
          clientName: '${booking.clientFirstName} ${booking.clientLastName}',
          date: _date!,
          time: _time,
          editable: editable && !_locked,
          onDateChanged: _setDate,
          onTimeChanged: _setTime,
          clientTimezoneNote: clientTimezoneNote,
          planLabel: planId == null || dayIndex == null
              ? null
              : '${booking.planName ?? ''} · '
                    '${planDayLabel(AppLocalizations.of(context), Localizations.localeOf(context).languageCode, dayIndex)}',
          onOpenPlan: planId == null
              ? null
              : () => context.go(Routes.coachPlan(planId)),
          firstDate: planStart,
          lastDate: _plan?.endDate == null ? null : dateOnly(_plan!.endDate!),
          dateError: dateCode == null
              ? null
              : dateCode == 'OUT_OF_RANGE'
              ? AppLocalizations.of(context).bookingDateOutOfPlan
              : fieldErrorMessage(AppLocalizations.of(context), dateCode),
        ),
      ),
      if (reason != null)
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
          child: BookingReadOnlyBanner(message: reason),
        ),
    ];
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final AsyncValue<Object>? result;
    switch (target) {
      case LibraryTarget(:final id?):
        final r = ref.watch(workoutProvider(id));
        final workout = r.value;
        // First load only; later refreshes (after a save) keep the draft.
        if (_draft == null && workout != null) {
          _draft = _loaded = WorkoutDraft.fromWorkout(workout);
        }
        result = r;
      case LibraryTarget():
        result = null;
      case BookingTarget(:final id):
        final r = ref.watch(scheduledWorkoutProvider(id));
        _takeBooking(r.value);
        final planId = r.value?.planId;
        // A failed plan load keeps today's rules.
        _plan = planId == null ? null : ref.watch(planProvider(planId)).value;
        result = r;
      case PlanTarget(:final planId, :final id):
        final r = ref.watch(
          planWorkoutProvider((planId: planId, workoutId: id)),
        );
        final loaded = r.value;
        if (loaded != null) _planWorkout = loaded;
        if (_draft == null && loaded != null) {
          _draft = _loaded = WorkoutDraft.fromWorkout(_asWorkout(loaded));
        }
        result = r;
    }
    final tabs = WorkoutsTabs(
      location: switch (target) {
        BookingTarget() => Routes.coachCalendar,
        PlanTarget() => Routes.coachPlans,
        LibraryTarget() => Routes.coachWorkoutLibrary,
      },
      calendarTarget: target is BookingTarget ? target.back : null,
    );
    final readOnly = _readOnly;
    final results = _results;
    _reportChanges();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final narrow = width < _narrowBreakpoint;
        final wide = width >= _wideBreakpoint;
        final gutter = narrow ? 16.0 : 32.0;
        final draft = _draft;
        if (draft == null) {
          return ListView(
            padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
            children: [
              tabs,
              const SizedBox(height: 16),
              _loadState(context, result!),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
              child: tabs,
            ),
            ...switch (target) {
              LibraryTarget(:final id) => [
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter - 8, 8, gutter, 8),
                  child: EditorHeader(
                    title: draft.name.trim(),
                    narrow: narrow,
                    existing: id != null,
                    onBack: _back,
                    onDuplicate: _locked || id == null
                        ? null
                        : () => _duplicate(id),
                    onDelete: _locked || id == null ? null : () => _delete(id),
                    onSave: _locked ? null : _save,
                  ),
                ),
              ],
              PlanTarget() => _planHeader(
                draft,
                narrow: narrow,
                gutter: gutter,
              ),
              BookingTarget() => _bookingHeader(
                target,
                draft,
                narrow: narrow,
                gutter: gutter,
              ),
            },
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: results != null
                        ? ListView(
                            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
                            children: [WorkoutResultsView(results: results)],
                          )
                        : _body(
                            context,
                            draft,
                            wide: wide,
                            readOnly: readOnly,
                            padding: EdgeInsets.fromLTRB(
                              gutter,
                              8,
                              wide ? 16 : gutter,
                              24,
                            ),
                          ),
                  ),
                  if (wide && !readOnly)
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 8, gutter, 16),
                      child: SizedBox(
                        width: 320,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppTokens.surface,
                            border: Border.all(color: AppTokens.border),
                            borderRadius: BorderRadius.circular(
                              AppTokens.radius,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: ExercisePicker(
                              key: const ValueKey('exercise-picker'),
                              canAdd: _canAdd,
                              onAdd: _add,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!readOnly)
              EditorBottomBar(
                exerciseCount: draft.exercises.length,
                gutter: gutter,
                onCancel: _back,
                onSave: _locked ? null : _save,
              ),
          ],
        );
      },
    );
  }

  Widget _loadState(BuildContext context, AsyncValue<Object> r) {
    final l = AppLocalizations.of(context);
    final booking = widget.target is BookingTarget;
    final plan = widget.target is PlanTarget;
    if (!r.hasError || r.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final error = r.error;
    final notFound =
        error is ApiError &&
        (error.code == 'WORKOUT_NOT_FOUND' || (plan && error.status == 404));
    return Column(
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.search_off, size: 40, color: AppTokens.textSubtle),
        const SizedBox(height: 12),
        Text(
          notFound
              ? (booking ? l.bookingGone : l.workoutNotFound)
              : errorMessage(
                  l,
                  error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
                ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (notFound)
          OutlinedButton(
            onPressed: _back,
            child: Text(
              booking
                  ? l.bookingBackToCalendar
                  : plan
                  ? l.planBackToPlan
                  : l.workoutBackToList,
            ),
          )
        else
          OutlinedButton(
            onPressed: () => switch (widget.target) {
              LibraryTarget(:final id?) => ref.invalidate(workoutProvider(id)),
              LibraryTarget() => null,
              BookingTarget(:final id) => ref.invalidate(
                scheduledWorkoutProvider(id),
              ),
              PlanTarget(:final planId, :final id) => ref.invalidate(
                planWorkoutProvider((planId: planId, workoutId: id)),
              ),
            },
            child: Text(l.retry),
          ),
      ],
    );
  }

  Widget _body(
    BuildContext context,
    WorkoutDraft draft, {
    required bool wide,
    required bool readOnly,
    required EdgeInsets padding,
  }) {
    final l = AppLocalizations.of(context);
    final exercises = draft.exercises;
    String? message(String path) {
      final code = _errors[path];
      return code == null ? null : fieldErrorMessage(l, code);
    }

    final allCollapsed = exercises.every((e) => e.collapsed);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: _fieldKey('name'),
          child: DraftTextField(
            key: const ValueKey('name'),
            value: draft.name,
            onChanged: (v) => _edit((d) => d.withName(v)),
            enabled: !readOnly,
            decoration: InputDecoration(
              labelText: l.workoutFieldName,
              errorText: message('name'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: _fieldKey('description'),
          child: DraftTextField(
            key: const ValueKey('description'),
            value: draft.description,
            onChanged: (v) => _edit((d) => d.withDescription(v)),
            enabled: !readOnly,
            keyboardType: TextInputType.multiline,
            minLines: 2,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: l.workoutFieldDescription,
              alignLabelWithHint: true,
              errorText: message('description'),
              errorMaxLines: 3,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!wide && !readOnly) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _canAdd ? _openPicker : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 18),
                  const SizedBox(width: 6),
                  Text(l.workoutAddExercise),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        KeyedSubtree(
          key: _fieldKey('exercises'),
          child: exercises.isEmpty
              ? EmptyExercises(error: message('exercises'))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () =>
                            _edit((d) => d.setAllCollapsed(!allCollapsed)),
                        icon: Icon(
                          allCollapsed ? Icons.unfold_more : Icons.unfold_less,
                          size: 18,
                        ),
                        label: Text(
                          allCollapsed
                              ? l.workoutExpandAll
                              : l.workoutCollapseAll,
                        ),
                      ),
                    ),
                    if (message('exercises') case final m?)
                      Text(
                        m,
                        style: const TextStyle(color: AppTokens.errorText),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
        ),
      ],
    );
    return ReorderableListView.builder(
      padding: padding,
      buildDefaultDragHandles: false,
      scrollCacheExtent: _cacheExtent,
      header: header,
      itemCount: exercises.length,
      // `to` is already the index in the resulting list, as moveExercise
      // expects (unlike the deprecated onReorder).
      onReorderItem: (from, to) {
        if (!readOnly) _edit((d) => d.moveExercise(from, to));
      },
      itemBuilder: (context, i) {
        final e = exercises[i];
        final groupedWithPrevious =
            e.group != null && i > 0 && exercises[i - 1].group == e.group;
        final groupedWithNext =
            e.group != null &&
            i + 1 < exercises.length &&
            exercises[i + 1].group == e.group;
        return Padding(
          key: ValueKey(e.key),
          padding: EdgeInsets.only(bottom: groupedWithNext ? 6 : 16),
          child: ExerciseCard(
            exercise: e,
            index: i,
            groupedWithPrevious: groupedWithPrevious,
            groupedWithNext: groupedWithNext,
            isLast: i == exercises.length - 1,
            errors: _errors,
            onEdit: _edit,
            fieldKey: _fieldKey,
            readOnly: readOnly,
          ),
        );
      },
    );
  }
}
