import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A themed card with standard padding and an optional tap (ink clipped to the
/// card radius). Use `color` only for the rare highlighted card.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final padded = Padding(padding: padding, child: child);
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? padded
          : InkWell(
              borderRadius: BorderRadius.circular(AppTokens.radius),
              onTap: onTap,
              child: padded,
            ),
    );
  }
}
