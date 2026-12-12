import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_card.dart';
import '../shell/coach_shell.dart';
import 'attention_list.dart';
import 'dashboard_repository.dart';
import 'dashboard_tiles.dart';
import 'today_strip.dart';

/// Page width from which the tiles sit four in a row and Needs attention and
/// Today side by side (the shell's wide breakpoint, measured on the page).
const dashboardWideBreakpoint = coachSidebarBreakpoint;

/// The coach's home across all clients (spec §4): tiles, Needs attention and
/// Today. Reloads whenever it is opened and from the refresh button.
class CoachDashboardPage extends ConsumerWidget {
  const CoachDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(coachDashboardProvider);
    void reload() => ref.invalidate(coachDashboardProvider);
    final dashboard = result.value;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= dashboardWideBreakpoint;
        final gutter = width < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.dashboardTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: l.dashboardRefresh,
                  onPressed: reload,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (result.hasError && !result.isLoading)
              _Message(
                icon: Icons.cloud_off_outlined,
                title: errorMessage(l, switch (result.error) {
                  final ApiError e => e,
                  _ => const ApiError(code: 'UNKNOWN'),
                }),
                action: OutlinedButton(onPressed: reload, child: Text(l.retry)),
              )
            else if (dashboard == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_isNewCoach(dashboard))
              _Message(
                icon: Icons.group_add_outlined,
                title: l.dashboardEmptyTitle,
                action: FilledButton(
                  onPressed: () => context.go(Routes.coachClients),
                  child: Text(l.dashboardEmptyAction),
                ),
              )
            else
              _Content(dashboard: dashboard, wide: wide),
          ],
        );
      },
    );
  }
}

/// No clients, no pending invitations and so nothing to show.
bool _isNewCoach(CoachDashboard d) =>
    d.clients.active == 0 &&
    d.clients.paused == 0 &&
    d.clients.invited == 0 &&
    d.attention.isEmpty &&
    d.today.isEmpty;

/// The tiles, then Needs attention and Today: side by side when [wide],
/// else stacked with Needs attention first. Today is hidden when empty.
class _Content extends StatelessWidget {
  const _Content({required this.dashboard, required this.wide});

  final CoachDashboard dashboard;
  final bool wide;

  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final attention = AttentionList(items: dashboard.attention);
    final today = dashboard.today.isEmpty
        ? null
        : TodayStrip(workouts: dashboard.today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardTiles(dashboard: dashboard, wide: wide),
        const SizedBox(height: 24),
        if (wide && today != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: attention),
              const SizedBox(width: _gap),
              Expanded(child: today),
            ],
          )
        else ...[
          attention,
          if (today != null) ...[const SizedBox(height: 24), today],
        ],
      ],
    );
  }
}

/// A card with an icon, a title and an action: the error and the new-coach
/// states.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.action,
  });

  final IconData icon;
  final String title;
  final Widget action;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
    child: Column(
      children: [
        Icon(icon, size: 40, color: AppTokens.textSubtle),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        action,
      ],
    ),
  );
}
