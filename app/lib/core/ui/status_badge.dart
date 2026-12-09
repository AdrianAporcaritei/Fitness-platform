import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum StatusKind { success, warning, info, error, neutral }

/// Text and surface colours of a status kind.
({Color fg, Color bg}) statusColours(StatusKind kind) => switch (kind) {
  StatusKind.success => (fg: AppTokens.success, bg: AppTokens.successSurface),
  StatusKind.warning => (fg: AppTokens.warning, bg: AppTokens.warningSurface),
  StatusKind.info => (fg: AppTokens.info, bg: AppTokens.infoSurface),
  StatusKind.error => (fg: AppTokens.errorText, bg: AppTokens.errorSurface),
  StatusKind.neutral => (fg: AppTokens.textSubtle, bg: AppTokens.surface2),
};

/// A pill with a short status label in the colour of its kind.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.kind, this.label, {super.key});

  final StatusKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = statusColours(kind);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium!
              .copyWith(color: c.fg, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
