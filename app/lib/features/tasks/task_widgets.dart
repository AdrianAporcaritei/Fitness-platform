import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/ui/app_snack.dart';
import 'tasks_repository.dart';

/// "Fri, Dec 25", with the year when it is not this one.
String taskDayLabel(DateTime day, String locale, {required DateTime now}) =>
    day.year == now.year
    ? DateFormat.MMMEd(locale).format(day)
    : DateFormat.yMMMEd(locale).format(day);

/// The id of the coach whose name a task row leaves out: the viewing coach, or
/// the client's current coach. [known] is false while that is still loading
/// (no names are shown then).
({bool known, String? id}) watchOwnCoach(
  WidgetRef ref, {
  required bool isCoach,
}) {
  if (isCoach) {
    final auth = ref.watch(authControllerProvider);
    return (known: true, id: auth is SignedIn ? auth.user.id : null);
  }
  final coach = ref.watch(myCoachIdProvider);
  return (known: coach.hasValue, id: coach.value);
}

/// Shows why a task write failed; reloads both lists when the task is gone or
/// closed. Takes what it needs up front: the widget may be gone by now.
void reportTaskError(
  ProviderContainer container,
  ScaffoldMessengerState messenger,
  AppLocalizations l,
  String clientId,
  Object error,
) {
  invalidateStaleTasks(container, clientId, error);
  showAppSnackOn(
    messenger,
    detailedErrorMessage(l, error),
    kind: SnackKind.error,
  );
}

void invalidateStaleTasks(
  ProviderContainer container,
  String clientId,
  Object error,
) {
  if (error is ApiError &&
      (error.code == 'TASK_NOT_OPEN' || error.code == 'TASK_NOT_FOUND')) {
    container
      ..invalidate(openTasksProvider(clientId))
      ..invalidate(taskHistoryProvider(clientId));
  }
}

/// Ticks [task] ([done]) or takes the tick back. A tick offers Undo. True when
/// the server accepted it.
Future<bool> setTaskDone(
  BuildContext context,
  WidgetRef ref, {
  required String clientId,
  required Task task,
  required bool done,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context);
  final actions = ref.read(taskActionsProvider);

  Future<bool> write(Future<void> Function(String, String) request) async {
    try {
      await request(clientId, task.id);
      return true;
    } catch (e) {
      reportTaskError(container, messenger, l, clientId, e);
      return false;
    }
  }

  final saved = await write(done ? actions.complete : actions.reopen);
  if (saved && done) {
    showAppSnackOn(
      messenger,
      l.taskMarkedDone,
      kind: SnackKind.success,
      persist: false,
      action: SnackBarAction(
        label: l.taskUndo,
        onPressed: () => write(actions.reopen),
      ),
    );
  }
  return saved;
}

/// The client's tick box of [task], disabled while a change is being saved and
/// when the task is not editable.
class TaskCheckbox extends ConsumerStatefulWidget {
  const TaskCheckbox({super.key, required this.clientId, required this.task});

  final String clientId;
  final Task task;

  @override
  ConsumerState<TaskCheckbox> createState() => _TaskCheckboxState();
}

class _TaskCheckboxState extends ConsumerState<TaskCheckbox> {
  /// The value being saved; kept until the reloaded task arrives.
  bool? _saving;

  @override
  void didUpdateWidget(TaskCheckbox old) {
    super.didUpdateWidget(old);
    if (!identical(old.task, widget.task)) _saving = null;
  }

  Future<void> _set(bool done) async {
    setState(() => _saving = done);
    final saved = await setTaskDone(
      context,
      ref,
      clientId: widget.clientId,
      task: widget.task,
      done: done,
    );
    if (!saved && mounted) setState(() => _saving = null);
  }

  @override
  Widget build(BuildContext context) => Checkbox(
    value: _saving ?? widget.task.status == TaskStatus.done,
    semanticLabel: widget.task.title,
    onChanged: widget.task.editable && _saving == null
        ? (v) => _set(v ?? false)
        : null,
  );
}

/// One task: [leading] (tick box or status icon), title, description, and
/// below them the due day (open tasks) or how it was closed. [ownCoach] comes
/// from [watchOwnCoach].
class TaskRow extends ConsumerWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.ownCoach,
    required this.isCoach,
    this.leading,
    this.onTap,
  });

  final Task task;
  final ({bool known, String? id}) ownCoach;

  /// The viewer: the client is told who cancelled a task.
  final bool isCoach;

  /// The status icon when null.
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final now = ref.watch(nowProvider)();
    final muted = text.bodySmall!.muted;

    final due = task.dueDate;
    final completed = task.completedAt;
    final description = task.description;
    final coachName = '${task.coach.firstName} ${task.coach.lastName}';
    // Only the author cancels, so this also says whose task it was.
    final cancelledByCoach = !isCoach && task.status == TaskStatus.cancelled;
    final details = <Widget>[
      if (task.status == TaskStatus.open && due != null)
        Text(l.taskDue(taskDayLabel(due, locale, now: now)), style: muted),
      if (task.overdue)
        Text(
          l.taskOverdue,
          style: text.bodySmall!.copyWith(color: AppTokens.errorText),
        ),
      if (task.status == TaskStatus.done && completed != null)
        Text(
          l.taskDoneOn(taskDayLabel(completed.toLocal(), locale, now: now)),
          style: muted,
        ),
      if (task.status == TaskStatus.cancelled)
        Text(
          cancelledByCoach ? l.taskCancelledBy(coachName) : l.taskCancelled,
          style: muted,
        ),
      if (!cancelledByCoach && ownCoach.known && task.coach.id != ownCoach.id)
        Text(l.taskFromCoach(coachName), style: muted),
    ];

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              child: Align(
                alignment: Alignment.topLeft,
                child: leading ?? _StatusIcon(task.status),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: text.bodyLarge),
                  if (description != null)
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium!.muted,
                    ),
                  if (details.isNotEmpty) Wrap(spacing: 12, children: details),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon(this.status);

  final TaskStatus status;

  @override
  Widget build(BuildContext context) => Icon(
    switch (status) {
      TaskStatus.done => Icons.check_circle_outline,
      TaskStatus.cancelled => Icons.cancel_outlined,
      _ => Icons.radio_button_unchecked,
    },
    size: 20,
    color: AppTokens.textMuted,
  );
}
