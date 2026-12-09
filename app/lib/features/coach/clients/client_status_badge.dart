import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/status_badge.dart';

String clientStatusLabel(AppLocalizations l, ClientListStatus status) =>
    switch (status) {
      ClientListStatus.invited => l.clientStatusInvited,
      ClientListStatus.active => l.clientStatusActive,
      ClientListStatus.paused => l.clientStatusPaused,
      ClientListStatus.ended => l.clientStatusEnded,
      ClientListStatus.$unknown => '—',
    };

class ClientStatusBadge extends StatelessWidget {
  const ClientStatusBadge(this.status, {super.key});

  final ClientListStatus status;

  @override
  Widget build(BuildContext context) {
    final kind = switch (status) {
      ClientListStatus.active => StatusKind.success,
      ClientListStatus.invited => StatusKind.info,
      ClientListStatus.paused => StatusKind.warning,
      _ => StatusKind.neutral,
    };
    return StatusBadge(
      kind,
      clientStatusLabel(AppLocalizations.of(context), status),
    );
  }
}
