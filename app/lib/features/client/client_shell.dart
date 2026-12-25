import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/avatars.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/pending_email_banner.dart';
import '../../core/widgets/user_avatar.dart';
import '../coach/shell/coach_shell.dart';
import '../messages/chat_session.dart';
import '../messages/messages_repository.dart';
import '../messages/unread_badge.dart';
import '../notifications/notification_bell.dart';
import '../notifications/notification_session.dart';

/// Below this width the navigation is a bottom bar, from it a side rail.
const clientShellBreakpoint = coachSidebarBreakpoint;

/// Layout of the client's pages: Home, Workouts, Meals, Progress, Messages
/// (with its unread badge) and Profile navigation, the email-confirmation
/// banner for an unverified client, and [child]. Keeps the live chat
/// connection open while the client is signed in.
class ClientShell extends ConsumerWidget {
  const ClientShell({super.key, required this.location, required this.child});

  /// The current path, used to highlight the active destination.
  final String location;
  final Widget child;

  static const _paths = [
    Routes.home,
    Routes.workouts,
    Routes.meals,
    Routes.progress,
    Routes.messages,
    Routes.profile,
  ];

  int get _selected {
    if (location.startsWith(Routes.workouts)) return 1;
    if (location.startsWith(Routes.meals)) return 2;
    if (location.startsWith(Routes.progress)) return 3;
    if (location.startsWith(Routes.messages)) return 4;
    if (location.startsWith(Routes.profile)) return 5;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    ref.watch(chatSessionProvider);
    ref.watch(notificationSessionProvider);
    final unread = ref.watch(unreadMessageCountProvider).value ?? 0;
    final messagesIcon = _MessagesIcon(unread);
    final hasAvatar = avatarAsset(user?.avatar) != null;
    final profileIcon = hasAvatar
        ? _AvatarIcon(user!.avatar!, selected: false)
        : const Icon(Icons.person_outline);
    final selectedProfileIcon = hasAvatar
        ? _AvatarIcon(user!.avatar!, selected: true)
        : const Icon(Icons.person);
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
    final signOut = IconButton(
      tooltip: l.signOut,
      onPressed: () => ref.read(authControllerProvider.notifier).logout(),
      color: AppTokens.textMuted,
      icon: const Icon(Icons.logout, size: 20),
    );
    void go(int i) => context.go(_paths[i]);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= clientShellBreakpoint) {
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NavigationRail(
                  backgroundColor: AppTokens.surface,
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: _selected,
                  onDestinationSelected: go,
                  leading: const NotificationBell(),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: signOut,
                      ),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: Text(l.clientNavHome),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.fitness_center),
                      label: Text(l.clientNavWorkouts),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.restaurant_menu),
                      label: Text(l.clientNavMeals),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.show_chart),
                      label: Text(l.clientNavProgress),
                    ),
                    NavigationRailDestination(
                      icon: messagesIcon,
                      label: Text(l.clientNavMessages),
                    ),
                    NavigationRailDestination(
                      icon: profileIcon,
                      selectedIcon: selectedProfileIcon,
                      label: Text(l.clientNavProfile),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppTokens.border),
                Expanded(child: SafeArea(left: false, child: content)),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTokens.surface,
            surfaceTintColor: Colors.transparent,
            title: const AppLogo(size: 28),
            actions: [
              const NotificationBell(),
              signOut,
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(top: false, bottom: false, child: content),
          bottomNavigationBar: NavigationBar(
            backgroundColor: AppTokens.surface,
            selectedIndex: _selected,
            onDestinationSelected: go,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l.clientNavHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.fitness_center),
                label: l.clientNavWorkouts,
              ),
              NavigationDestination(
                icon: const Icon(Icons.restaurant_menu),
                label: l.clientNavMeals,
              ),
              NavigationDestination(
                icon: const Icon(Icons.show_chart),
                label: l.clientNavProgress,
              ),
              NavigationDestination(
                icon: messagesIcon,
                label: l.clientNavMessages,
              ),
              NavigationDestination(
                icon: profileIcon,
                selectedIcon: selectedProfileIcon,
                label: l.clientNavProfile,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The chosen avatar as the Profile destination's icon, as big as the other
/// icons; a ring marks the selected state.
class _AvatarIcon extends StatelessWidget {
  const _AvatarIcon(this.avatar, {required this.selected});

  final String avatar;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(selected ? 'nav-avatar-selected' : 'nav-avatar'),
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: selected
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTokens.accent, width: 2),
            )
          : null,
      // The destination's label names it, so the avatar needs no name.
      child: UserAvatar(name: '', avatar: avatar, radius: selected ? 10 : 12),
    );
  }
}

/// The Messages destination's icon, with the unread count over its corner.
class _MessagesIcon extends StatelessWidget {
  const _MessagesIcon(this.unread);

  final int unread;

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.chat_bubble_outline);
    if (unread <= 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          left: 14,
          top: -8,
          child: UnreadBadge(unread, key: const ValueKey('nav-messages-badge')),
        ),
      ],
    );
  }
}
