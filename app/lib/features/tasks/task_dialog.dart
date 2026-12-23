import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/widgets/form_error_banner.dart';
import '../client_profile/date_picker_form_field.dart';
import '../client_profile/server_errors.dart';
import '../coach/workouts/calendar/calendar_dates.dart';
import '../overview/overview_repository.dart';
import 'task_widgets.dart';
import 'tasks_repository.dart';

const maxTaskTitleLength = 200;
const maxTaskDescriptionLength = 2000;

/// The client's today, for [showTaskDialog], from their overview (the device's
/// day if that fails). Null while it loads: the caller keeps its button off.
DateTime? watchClientToday(WidgetRef ref, String clientId) {
  final overview = ref.watch(
    overviewProvider((clientId: clientId, date: null)),
  );
  final today = overview.value?.today;
  if (today != null) return today;
  return overview.hasError ? dateOnly(ref.watch(nowProvider)()) : null;
}

/// Add a task for the client, or edit [task].
Future<void> showTaskDialog(
  BuildContext context, {
  required String clientId,
  Task? task,
  required DateTime clientToday,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) =>
      TaskDialog(clientId: clientId, task: task, clientToday: clientToday),
);

class TaskDialog extends ConsumerStatefulWidget {
  const TaskDialog({
    super.key,
    required this.clientId,
    this.task,
    required this.clientToday,
  });

  final String clientId;
  final Task? task;

  /// The earliest due day that can be picked.
  final DateTime clientToday;

  @override
  ConsumerState<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends ConsumerState<TaskDialog> {
  final _server = ServerErrors();
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final _description = TextEditingController(
    text: widget.task?.description ?? '',
  );
  late DateTime? _due = widget.task?.dueDate;
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _valid => _title.text.trim().isNotEmpty;

  Future<void> _write(
    Future<void> Function(TaskActions actions) request,
  ) async {
    if (_submitting) return;
    setState(() {
      _server.clear();
      _submitting = true;
    });
    final l = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context);
    try {
      await request(ref.read(taskActionsProvider));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      invalidateStaleTasks(container, widget.clientId, e);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _server.set(
          l,
          e is ApiError ? e : const ApiError(code: 'UNKNOWN'),
          const {'title', 'description', 'dueDate'},
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_valid) return;
    final description = _description.text.trim();
    final body = TaskRequest(
      title: _title.text.trim(),
      description: description.isEmpty ? null : description,
      dueDate: _due,
    );
    final task = widget.task;
    await _write(
      (actions) => task == null
          ? actions.create(widget.clientId, body)
          : actions.update(widget.clientId, task.id, body),
    );
  }

  Future<void> _cancelTask(Task task) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.taskCancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.taskCancelConfirmNo),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.taskCancelConfirmYes),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _write((actions) => actions.cancel(widget.clientId, task.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final task = widget.task;
    final banner = _server.banner;
    final today = dateOnly(widget.clientToday);
    final limit = addDays(today, 365 * 2);
    final due = _due;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                task == null ? l.taskDialogNewTitle : l.taskDialogEditTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              if (banner != null) ...[
                FormErrorBanner(banner),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _title,
                maxLength: maxTaskTitleLength,
                onChanged: (_) => setState(() => _server.clearField('title')),
                decoration: InputDecoration(
                  labelText: l.taskFieldTitle,
                  errorText: _server.field(l, 'title'),
                  errorMaxLines: 3,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _description,
                maxLength: maxTaskDescriptionLength,
                minLines: 3,
                maxLines: 8,
                onChanged: (_) =>
                    setState(() => _server.clearField('description')),
                decoration: InputDecoration(
                  labelText: l.taskFieldDescription,
                  alignLabelWithHint: true,
                  errorText: _server.field(l, 'description'),
                  errorMaxLines: 3,
                ),
              ),
              const SizedBox(height: 8),
              DatePickerFormField(
                label: l.taskFieldDue,
                value: due,
                firstDate: today,
                lastDate: due != null && due.isAfter(limit) ? due : limit,
                initialPickerDate: today,
                errorText: _server.field(l, 'dueDate'),
                onChanged: (day) => setState(() {
                  _due = day;
                  _server.clearField('dueDate');
                }),
              ),
              const SizedBox(height: 24),
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                overflowSpacing: 8,
                children: [
                  if (task != null)
                    TextButton(
                      onPressed: _submitting ? null : () => _cancelTask(task),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTokens.errorText,
                      ),
                      child: Text(l.taskCancelAction),
                    )
                  else
                    const SizedBox.shrink(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTokens.textMuted,
                        ),
                        child: Text(l.cancel),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _valid && !_submitting ? _save : null,
                        child: _submitting
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l.save),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
