import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/ui/app_card.dart';

/// The four dashboard tiles (spec §4): Clients, Workouts this week, Food
/// logged today and Need attention; four in a row when [wide], else 2 × 2.
class DashboardTiles extends StatelessWidget {
  const DashboardTiles({
    super.key,
    required this.dashboard,
    required this.wide,
  });

  final CoachDashboard dashboard;
  final bool wide;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = dashboard;
    final food = d.foodToday;
    final tiles = [
      _Tile(
        title: l.dashboardClientsTile,
        value: l.dashboardClientsActive(d.clients.active),
        note: '${l.dashboardClientsPaused(d.clients.paused)} · '
            '${l.dashboardClientsInvited(d.clients.invited)}',
      ),
      _Tile(
        title: l.dashboardWorkoutsTile,
        value: l.dashboardOfTotal(
          d.week.workoutsCompleted,
          d.week.workoutsScheduled,
        ),
      ),
      _Tile(
        title: l.dashboardFoodTile,
        value: food.withTarget == 0
            ? '—'
            : l.dashboardOfTotal(food.logged, food.withTarget),
      ),
      _Tile(title: l.dashboardAttentionTile, value: '${d.attention.length}'),
    ];
    final columns = wide ? 4 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < tiles.length; i += columns) ...[
          if (i > 0) const SizedBox(height: _gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + columns; j++) ...[
                  if (j > i) const SizedBox(width: _gap),
                  Expanded(child: tiles[j]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A muted title over a large [value] and an optional [note].
class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.value, this.note});

  final String title;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final note = this.note;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.labelLarge?.muted),
          const SizedBox(height: 10),
          Text(value, style: text.headlineSmall),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(note, style: text.bodySmall?.muted),
          ],
        ],
      ),
    );
  }
}
