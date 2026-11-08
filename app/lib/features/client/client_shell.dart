import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pending_email_banner.dart';
import '../coach/shell/coach_shell.dart';

/// Below this width the navigation is a bottom bar, from it a side rail.
const clientShellBreakpoint = coachSidebarBreakpoint;

/// Layout of the client's pages: Home, Workouts and Profile navigation, the
/// email-confirmation banner for an unverified client, and [child].
class ClientShell extends ConsumerWidget {
  const ClientShell({super.key, required this.location, required this.child});

  /// The current path, used to highlight the active destination.
  final String location;
  final Widget child;

  static const _paths = [Routes.home, Routes.workouts, Routes.profile];

  int get _selected {
    if (location.startsWith(Routes.workouts)) return 1;
    if (location.startsWith(Routes.profile)) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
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
                      icon: const Icon(Icons.person_outline),
                      selectedIcon: const Icon(Icons.person),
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
          body: SafeArea(bottom: false, child: content),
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
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: l.clientNavProfile,
              ),
            ],
          ),
        );
      },
    );
  }
}
