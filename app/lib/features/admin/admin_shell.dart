import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/language_switch.dart';
import '../../core/widgets/pending_email_banner.dart';
import '../../core/widgets/sidebar_nav_item.dart';
import '../coach/shell/coach_shell.dart' show coachSidebarBreakpoint;
import 'admin_repository.dart';

/// Layout of every admin page: sidebar navigation (Overview, Coaches,
/// Clients, Security; a drawer on narrow screens), the email-confirmation
/// banner for an unverified admin, and [child]. Unlike the other shells it
/// starts no chat or notification session: admins have neither.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  /// The current path, used to highlight the active section.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= coachSidebarBreakpoint) {
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 240, child: _Sidebar(location: location)),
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
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: AppLocalizations.of(context).openMenu,
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ),
          drawer: Drawer(
            backgroundColor: AppTokens.surface,
            child: _Sidebar(location: location, inDrawer: true),
          ),
          body: SafeArea(top: false, child: content),
        );
      },
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location, this.inDrawer = false});

  final String location;
  final bool inDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // An account page belongs to the list of its role, once that is known.
    final segments = Uri.parse(location).pathSegments;
    final role = location.startsWith(Routes.adminUser(''))
        ? ref.watch(
            adminUserProvider(segments.last).select((a) => a.value?.role),
          )
        : null;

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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppLogo(size: 32),
                ),
              ),
              const SizedBox(height: 24),
              SidebarNavItem(
                icon: Icons.space_dashboard_outlined,
                label: l.adminOverview,
                selected: location == Routes.admin,
                onTap: () => go(Routes.admin),
              ),
              SidebarNavItem(
                icon: Icons.sports_outlined,
                label: l.adminCoaches,
                selected:
                    location.startsWith(Routes.adminCoaches) ||
                    role == AdminUserRole.coach,
                onTap: () => go(Routes.adminCoaches),
              ),
              SidebarNavItem(
                icon: Icons.people_outline,
                label: l.adminClients,
                selected:
                    location.startsWith(Routes.adminClients) ||
                    role == AdminUserRole.client,
                onTap: () => go(Routes.adminClients),
              ),
              SidebarNavItem(
                icon: Icons.shield_outlined,
                label: l.adminSecurity,
                selected: location == Routes.adminSecurity,
                onTap: () => go(Routes.adminSecurity),
              ),
              const Spacer(),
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
