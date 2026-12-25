import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/status_badge.dart';
import '../../../core/widgets/user_avatar.dart';
import '../clients/client_list_query.dart';
import 'dashboard_format.dart';

/// "Needs attention": a row per client or invitation with a chip per reason;
/// "Everyone's on track" when there is none. A client row opens the client
/// page, an invitation row the Clients page filtered to invited.
class AttentionList extends StatelessWidget {
  const AttentionList({super.key, required this.items});

  final List<AttentionItem> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.dashboardNeedsAttention, style: text.titleMedium),
        const SizedBox(height: 8),
        if (items.isEmpty)
          AppCard(
            child: Text(l.dashboardAllClear, style: text.bodyMedium?.muted),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: AppTokens.border),
                  _Row(item: items[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// The Clients page with its Invited filter, as that page writes its URL.
final _invitedClients = Uri(
  path: Routes.coachClients,
  queryParameters: const ClientListQuery(status: ClientListStatus.invited)
      .toQueryParameters(),
).toString();

class _Row extends StatelessWidget {
  const _Row({required this.item});

  final AttentionItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final target = switch (item.kind) {
      AttentionItemKind.client => Routes.coachClient(item.id),
      AttentionItemKind.invitation => _invitedClients,
      AttentionItemKind.$unknown => null,
    };
    final name = item.name.isEmpty && item.kind == AttentionItemKind.invitation
        ? l.dashboardInvitationUnnamed
        : item.name;
    final reasons = [for (final r in item.reasons) reasonText(l, r)]
        .where((s) => s.isNotEmpty);
    return InkWell(
      onTap: target == null ? null : () => context.go(target),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // An invitation is not an account yet: no avatar.
            if (item.kind == AttentionItemKind.client) ...[
              UserAvatar(name: name, avatar: item.avatar, radius: 16),
              const SizedBox(width: 10),
            ] else
              // As wide as an avatar and its gap: the names line up.
              const SizedBox(width: 42),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (reasons.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final r in reasons)
                          StatusBadge(StatusKind.warning, r),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
