import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart' hide UnreadNotificationCount;
import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import 'notifications_repository.dart';

/// Opens the notifications page; shows how many are unread.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key = const ValueKey('notification-bell')});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final isCoach =
        auth is SignedIn && auth.user.role == UserResponseRole.coach;
    final unread = ref.watch(unreadNotificationCountProvider).value ?? 0;
    const icon = Icon(Icons.notifications_outlined);
    return IconButton(
      tooltip: l.notificationsOpen,
      color: AppTokens.textMuted,
      icon: unread > 0
          ? Semantics(
              label: l.notificationsUnreadBadge(unread),
              excludeSemantics: true,
              child: Badge(
                label: Text(unread > 99 ? '99+' : '$unread'),
                backgroundColor: AppTokens.accent,
                textColor: AppTokens.onAccent,
                child: icon,
              ),
            )
          : icon,
      onPressed: () => context.go(
        isCoach ? Routes.coachNotifications : Routes.notifications,
      ),
    );
  }
}
