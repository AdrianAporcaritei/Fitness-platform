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
import '../../../core/widgets/sidebar_nav_item.dart';
import '../../../core/widgets/user_avatar.dart';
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
              SidebarNavItem(
                icon: Icons.space_dashboard_outlined,
                label: l.navDashboard,
                selected: location.startsWith(Routes.coachDashboard),
                onTap: () => go(Routes.coachDashboard),
              ),
              SidebarNavItem(
                icon: Icons.people_outline,
                label: l.navClients,
                selected: location.startsWith(Routes.coachClients),
                onTap: () => go(Routes.coachClients),
              ),
              SidebarNavItem(
                icon: Icons.fitness_center,
                label: l.navWorkouts,
                selected: location.startsWith(Routes.coachWorkouts),
                onTap: () => go(Routes.coachWorkoutLibrary),
              ),
              SidebarNavItem(
                icon: Icons.restaurant_menu,
                label: l.navNutrition,
                selected: location.startsWith(Routes.coachNutrition),
                onTap: () => go(Routes.coachFoods),
              ),
              SidebarNavItem(
                key: const ValueKey('nav-messages'),
                icon: Icons.chat_bubble_outline,
                label: l.navMessages,
                selected: location.startsWith(Routes.coachMessages),
                trailing: switch (ref.watch(unreadMessageCountProvider).value) {
                  final count? when count > 0 => UnreadBadge(count),
                  _ => null,
                },
                onTap: () => go(Routes.coachMessages),
              ),
              const Spacer(),
              if (user != null)
                _UserBlock(
                  user: user,
                  selected: location.startsWith(Routes.coachProfile),
                  onTap: () => go(Routes.coachProfile),
                ),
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

/// The signed-in coach, opening their profile.
class _UserBlock extends StatelessWidget {
  const _UserBlock({
    required this.user,
    required this.selected,
    required this.onTap,
  });

  final UserResponse user;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = '${user.firstName} ${user.lastName}';
    final radius = BorderRadius.circular(AppTokens.radiusSmall);
    return Tooltip(
      message: l.coachOpenProfile,
      child: Material(
        color: selected ? AppTokens.surface3 : Colors.transparent,
        borderRadius: radius,
        child: MergeSemantics(
          child: Semantics(
            key: const ValueKey('sidebar-profile'),
            button: true,
            selected: selected,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    UserAvatar(
                      name: name,
                      avatar: user.avatar,
                      // The default would vanish into the selected row.
                      backgroundColor: selected ? AppTokens.surface : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            l.roleCoach,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.subtle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
