import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart' hide UnreadNotificationCount;
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/time.dart';
import '../../core/ui/app_snack.dart';
import 'notification_target.dart';
import 'notification_text.dart';
import 'notifications_repository.dart';

/// The signed-in user's notifications, newest first, a page at a time.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  /// Runs a list action, reporting its failure in a snack bar.
  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on ApiError catch (e) {
      if (!messenger.mounted) return;
      showAppSnackOn(messenger, errorMessage(l, e), kind: SnackKind.error);
    }
  }

  void _open(BuildContext context, WidgetRef ref, AppNotification n) {
    if (n.readAt == null) {
      // Not awaited: the tap leaves at once, and a failure only means the
      // row stays unread.
      unawaited(
        ref
            .read(notificationListProvider.notifier)
            .markRead(n.id)
            .catchError((Object _) {}, test: (e) => e is ApiError),
      );
    }
    final target = notificationTarget(n);
    if (target == null) {
      showAppSnack(
        context,
        AppLocalizations.of(context).notificationUnavailable,
      );
    } else {
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final value = ref.watch(notificationListProvider);
    final list = value.value;
    final now = ref.watch(nowProvider)();
    // The count covers rows that are not loaded.
    final hasUnread =
        (ref.watch(unreadNotificationCountProvider).value ?? 0) > 0 ||
        (list?.items.any((n) => n.readAt == null) ?? false);

    final List<Widget> body;
    if (list == null) {
      final error = value.error;
      body = [
        if (error == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          Text(
            detailedErrorMessage(l, error),
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => ref.invalidate(notificationListProvider),
              child: Text(l.retry),
            ),
          ),
        ],
      ];
    } else if (list.items.isEmpty) {
      body = [
        Text(
          l.notificationsEmpty,
          textAlign: TextAlign.center,
          style: text.bodyMedium!.muted,
        ),
      ];
    } else {
      body = [
        for (final n in list.items)
          _NotificationTile(
            key: ValueKey('notification-${n.id}'),
            notification: n,
            now: now,
            onTap: () => _open(context, ref, n),
          ),
        if (list.hasMore) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => _run(
                context,
                ref.read(notificationListProvider.notifier).loadMore,
              ),
              child: Text(l.notificationsLoadMore),
            ),
          ),
        ],
      ];
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            // Wraps the action under the title on narrow screens.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(l.notificationsTitle, style: text.headlineSmall),
                TextButton(
                  onPressed: hasUnread
                      ? () => _run(
                          context,
                          ref
                              .read(notificationListProvider.notifier)
                              .markAllRead,
                        )
                      : null,
                  child: Text(l.notificationsMarkAllRead),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...body,
          ],
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    super.key,
    required this.notification,
    required this.now,
    required this.onTap,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final text = Theme.of(context).textTheme;
    final n = notification;
    final unread = n.readAt == null;
    final time = relativeTimeLabel(l, locale, n.createdAt, now: now);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(_icon(n.type), color: AppTokens.textMuted),
      title: Text(
        notificationText(l, locale, n),
        style: text.bodyMedium!.copyWith(
          fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time, style: text.bodySmall!.muted),
          if (!n.available)
            Text(l.notificationUnavailable, style: text.bodySmall!.subtle),
        ],
      ),
      trailing: unread
          ? Container(
              key: ValueKey('notification-dot-${n.id}'),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppTokens.accent,
                shape: BoxShape.circle,
              ),
            )
          : null,
      onTap: onTap,
    );
  }

  static IconData _icon(NotificationType type) => switch (type) {
    NotificationType.workoutCompleted => Icons.check_circle_outline,
    NotificationType.workoutSkipped => Icons.cancel_outlined,
    NotificationType.recipeCustomized => Icons.restaurant_menu,
    NotificationType.workoutAssigned => Icons.fitness_center,
    NotificationType.mealPlanAssigned => Icons.restaurant,
    NotificationType.weeklyReviewPosted => Icons.rate_review_outlined,
    NotificationType.nutritionDayReviewed => Icons.fact_check_outlined,
    NotificationType.taskAssigned => Icons.checklist,
    NotificationType.taskCompleted => Icons.task_alt,
    NotificationType.$unknown => Icons.notifications_outlined,
  };
}
