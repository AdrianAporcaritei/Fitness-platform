import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// 1–5 stars. With [onChanged] each star is a button (`star-<n>` keys);
/// tapping the current value again clears it. Without it, display only.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.value, this.onChanged, this.size});

  final int? value;
  final ValueChanged<int?>? onChanged;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final current = value ?? 0;
    final iconSize = size ?? (onChanged == null ? 18 : 32);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= 5; n++)
          if (onChanged == null)
            Icon(
              n <= current ? Icons.star : Icons.star_border,
              size: iconSize,
              color: n <= current ? AppTokens.accent : AppTokens.textSubtle,
            )
          else
            IconButton(
              key: ValueKey('star-$n'),
              onPressed: () => onChanged!(n == value ? null : n),
              iconSize: iconSize,
              tooltip: '$n',
              icon: Icon(
                n <= current ? Icons.star : Icons.star_border,
                color: n <= current ? AppTokens.accent : AppTokens.textSubtle,
              ),
            ),
      ],
    );
  }
}
