import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/pending_email_banner.dart';
import '../../messages/chat_session.dart';
import '../../messages/messages_repository.dart';
import '../../messages/unread_badge.dart';
import '../../notifications/notification_bell.dart';
import '../../notifications/notification_session.dart';

/// Below this width the sidebar moves into a drawer.
const coachSidebarBreakpoint = 840.0;

/// Layout of every coach page: sidebar navigation (Dashboard, Clients,
/// Workouts, Nutrition, Messages with its unread badge), the
/// email-confirmation banner for an unverified coach, and [child]. Keeps the
/// chat session (live socket) running while the coach is signed in.
class CoachShell extends ConsumerWidget {
  const CoachShell({super.key, required this.location, required this.child});

  /// The current path, used to highlight the active section.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    ref.watch(chatSessionProvider);
    ref.watch(notificationSessionProvider);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (user?.status == UserResponseStatus.pending)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PendingEmailBanner(email: user!.email),
          ),
        Expanded(child: child),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= coachSidebarBreakpoint) {
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: _Sidebar(location: location, user: user),
                ),
                const VerticalDivider(width: 1, color: AppTokens.border),
                Expanded(child: SafeArea(left: false, child: content)),
              ],
            ),
          );
        }
        final l = AppLocalizations.of(context);
        // The sidebar's badge is hidden in the closed drawer: the menu
        // button carries the count instead.
        final unread = ref.watch(unreadMessageCountProvider).value ?? 0;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTokens.surface,
            surfaceTintColor: Colors.transparent,
            title: const AppLogo(size: 28),
            actions: const [NotificationBell()],
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: l.openMenu,
                icon: unread > 0
                    ? Semantics(
                        key: const ValueKey('menu-unread'),
                        label: l.messagesUnreadBadge(unread),
                        excludeSemantics: true,
                        child: Badge(
                          label: Text(unread > 99 ? '99+' : '$unread'),
                          backgroundColor: AppTokens.accent,
                          textColor: AppTokens.onAccent,
                          child: const Icon(Icons.menu),
                        ),
                      )
                    : const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ),
          drawer: Drawer(
            backgroundColor: AppTokens.surface,
            child: _Sidebar(location: location, user: user, inDrawer: true),
          ),
          body: SafeArea(top: false, child: content),
        );
      },
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.location,
    required this.user,
    this.inDrawer = false,
  });

  final String location;
  final UserResponse? user;
  final bool inDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = this.user;

    void go(String path) {
      if (inDrawer) Navigator.of(context).pop();
      context.go(path);
    }

    return ColoredBox(
      color: AppTokens.surface,
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                // In the drawer the bell is already in the app bar.
                child: Row(
                  children: [
                    const Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppLogo(size: 32),
                      ),
                    ),
                    if (!inDrawer) const NotificationBell(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _NavItem(
                icon: Icons.space_dashboard_outlined,
                label: l.navDashboard,
                selected: location.startsWith(Routes.coachDashboard),
                onTap: () => go(Routes.coachDashboard),
              ),
              _NavItem(
                icon: Icons.people_outline,
                label: l.navClients,
                selected: location.startsWith(Routes.coachClients),
                onTap: () => go(Routes.coachClients),
              ),
              _NavItem(
                icon: Icons.fitness_center,
                label: l.navWorkouts,
                selected: location.startsWith(Routes.coachWorkouts),
                onTap: () => go(Routes.coachWorkoutLibrary),
              ),
              _NavItem(
                icon: Icons.restaurant_menu,
                label: l.navNutrition,
                selected: location.startsWith(Routes.coachNutrition),
                onTap: () => go(Routes.coachFoods),
              ),
              _NavItem(
                key: const ValueKey('nav-messages'),
                icon: Icons.chat_bubble_outline,
                label: l.navMessages,
                selected: location.startsWith(Routes.coachMessages),
                badge: ref.watch(unreadMessageCountProvider).value ?? 0,
                onTap: () => go(Routes.coachMessages),
              ),
              const Spacer(),
              if (user != null) _UserBlock(user: user),
              const SizedBox(height: 8),
              Row(
                children: [
                  const LanguageSwitch(),
                  const Spacer(),
                  IconButton(
                    tooltip: l.signOut,
                    onPressed: () =>
                        ref.read(authControllerProvider.notifier).logout(),
                    color: AppTokens.textMuted,
                    icon: const Icon(Icons.logout, size: 20),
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

/// A sidebar entry; [badge] > 0 shows an unread count.
class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTokens.text : AppTokens.textMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? AppTokens.surface3 : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? AppTokens.accent : color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style:
                        (selected
                                ? Theme.of(context).textTheme.labelLarge
                                : Theme.of(context).textTheme.bodyMedium)
                            ?.copyWith(color: color),
                  ),
                ),
                if (badge > 0) UnreadBadge(badge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UserBlock extends StatelessWidget {
  const _UserBlock({required this.user});

  final UserResponse user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final initials = [user.firstName, user.lastName]
        .where((s) => s.isNotEmpty)
        .map((s) => s.characters.first.toUpperCase())
        .join();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTokens.surface3,
            child: Text(
              initials,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user.firstName} ${user.lastName}',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  l.roleCoach,
                  style: Theme.of(context).textTheme.labelMedium?.subtle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
