import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/status_badge.dart';

String adminStatusLabel(AppLocalizations l, AdminUserStatus status) =>
    switch (status) {
      AdminUserStatus.pending => l.adminStatusPending,
      AdminUserStatus.active => l.adminStatusActive,
      AdminUserStatus.suspended => l.adminStatusSuspended,
      AdminUserStatus.$unknown => '—',
    };

/// An account's status.
class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge(this.status, {super.key});

  final AdminUserStatus status;

  @override
  Widget build(BuildContext context) => StatusBadge(switch (status) {
    AdminUserStatus.active => StatusKind.success,
    AdminUserStatus.pending => StatusKind.warning,
    AdminUserStatus.suspended => StatusKind.error,
    AdminUserStatus.$unknown => StatusKind.neutral,
  }, adminStatusLabel(AppLocalizations.of(context), status));
}

/// The state of a client's relationship with their current coach.
class AdminRelationshipBadge extends StatelessWidget {
  const AdminRelationshipBadge(this.status, {super.key});

  final AdminRelationshipStatus status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return switch (status) {
      AdminRelationshipStatus.active => StatusBadge(
        StatusKind.success,
        l.clientStatusActive,
      ),
      AdminRelationshipStatus.paused => StatusBadge(
        StatusKind.warning,
        l.clientStatusPaused,
      ),
      AdminRelationshipStatus.$unknown => const SizedBox.shrink(),
    };
  }
}
