import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../client_profile/client_profile_repository.dart';
import '../client_profile/section_card.dart';
import 'task_dialog.dart';
import 'task_widgets.dart';
import 'tasks_repository.dart';

/// How many open tasks the card shows.
const tasksCardLimit = 5;

/// The first open tasks of a client, with See all. The coach ([isCoach]) gets
/// Add task while they can write; the client ticks tasks off, and sees nothing
/// (not even spacing) while loading, on error or without open tasks.
class TasksCard extends ConsumerWidget {
  const TasksCard({super.key, required this.clientId, required this.isCoach});

  final String clientId;
  final bool isCoach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(openTasksProvider(clientId));
    if (!isCoach && value.value?.isEmpty != false) {
      return const SizedBox.shrink();
    }
    final canWrite =
        isCoach &&
        ref.watch(clientSummaryProvider(clientId)).value?.canWrite == true;
    final today = canWrite ? watchClientToday(ref, clientId) : null;
    final ownCoach = watchOwnCoach(ref, isCoach: isCoach);
    return SectionCard.async<List<Task>>(
      title: l.tasksTitle,
      action: canWrite
          ? TextButton.icon(
              onPressed: today == null
                  ? null
                  : () => showTaskDialog(
                      context,
                      clientId: clientId,
                      clientToday: today,
                    ),
              icon: const Icon(Icons.add_task, size: 18),
              label: Text(l.tasksAdd),
            )
          : null,
      value: value,
      onRetry: () => ref.invalidate(openTasksProvider(clientId)),
      data: (tasks) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tasks.isEmpty)
            Text(
              l.tasksEmptyOpen,
              style: Theme.of(context).textTheme.bodyMedium!.muted,
            ),
          for (final task in tasks.take(tasksCardLimit))
            TaskRow(
              key: ValueKey(task.id),
              task: task,
              ownCoach: ownCoach,
              isCoach: isCoach,
              leading: isCoach
                  ? null
                  : TaskCheckbox(clientId: clientId, task: task),
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(
              isCoach ? Routes.coachClientTasks(clientId) : Routes.tasks,
            ),
            child: Text(l.tasksSeeAll(tasks.length)),
          ),
        ],
      ),
    );
  }
}
