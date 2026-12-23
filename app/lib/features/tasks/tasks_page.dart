import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/notice_banner.dart';
import '../client_profile/client_profile_repository.dart';
import '../client_profile/section_card.dart';
import 'task_dialog.dart';
import 'task_widgets.dart';
import 'tasks_repository.dart';

/// A client's open tasks and history. The coach ([isCoach]) adds tasks and
/// taps their own editable ones to change them; the client ticks and undoes.
class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key, required this.clientId, required this.isCoach});

  final String clientId;
  final bool isCoach;

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  bool _loadingMore = false;

  Future<void> _loadMore() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context);
    setState(() => _loadingMore = true);
    try {
      await ref.read(taskHistoryProvider(widget.clientId).notifier).loadMore();
    } catch (e) {
      reportTaskError(container, messenger, l, widget.clientId, e);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final clientId = widget.clientId;
    final isCoach = widget.isCoach;
    final open = ref.watch(openTasksProvider(clientId));
    final history = ref.watch(taskHistoryProvider(clientId));
    final canWrite = isCoach
        ? ref.watch(clientSummaryProvider(clientId)).value?.canWrite
        : null;
    final today = canWrite == true ? watchClientToday(ref, clientId) : null;
    final ownCoach = watchOwnCoach(ref, isCoach: isCoach);
    // Cancelled tasks are never tickable, so they say nothing about access.
    final locked =
        !isCoach &&
        [
          ...?open.value,
          ...?history.value?.items,
        ].any((t) => t.status != TaskStatus.cancelled && !t.editable);

    Widget row(Task task) => TaskRow(
      key: ValueKey(task.id),
      task: task,
      ownCoach: ownCoach,
      isCoach: isCoach,
      leading: isCoach || task.status == TaskStatus.cancelled
          ? null
          : TaskCheckbox(clientId: clientId, task: task),
      onTap: today != null && task.editable
          ? () => showTaskDialog(
              context,
              clientId: clientId,
              task: task,
              clientToday: today,
            )
          : null,
    );

    Widget empty(String message) =>
        Text(message, style: text.bodyMedium!.muted);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            Row(
              children: [
                if (isCoach) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => context.go(Routes.coachClient(clientId)),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(child: Text(l.tasksTitle, style: text.headlineSmall)),
                if (canWrite == true)
                  FilledButton.icon(
                    onPressed: today == null
                        ? null
                        : () => showTaskDialog(
                            context,
                            clientId: clientId,
                            clientToday: today,
                          ),
                    icon: const Icon(Icons.add_task, size: 18),
                    label: Text(l.tasksAdd),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (canWrite == false) ...[
              NoticeBanner(l.tasksPausedBanner),
              const SizedBox(height: 16),
            ],
            SectionCard.async<List<Task>>(
              title: l.tasksOpen,
              value: open,
              onRetry: () => ref.invalidate(openTasksProvider(clientId)),
              data: (tasks) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (locked) ...[
                    empty(l.taskReadOnlyNote),
                    const SizedBox(height: 8),
                  ],
                  if (tasks.isEmpty) empty(l.tasksEmptyOpen),
                  for (final task in tasks) row(task),
                ],
              ),
            ),
            SectionCard.async<TaskHistoryState>(
              title: l.tasksHistory,
              value: history,
              onRetry: () => ref.invalidate(taskHistoryProvider(clientId)),
              data: (state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.items.isEmpty) empty(l.tasksEmptyHistory),
                  for (final task in state.items) row(task),
                  if (state.hasMore) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton(
                        onPressed: _loadingMore ? null : _loadMore,
                        child: Text(l.tasksLoadMore),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
