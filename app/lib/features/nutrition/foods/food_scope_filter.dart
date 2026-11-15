import 'package:flutter/material.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';

/// All / Mine / Library switch for the food lists. [options] picks which
/// segments show.
class FoodScopeFilter extends StatelessWidget {
  const FoodScopeFilter({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final FoodListScope value;
  final List<FoodListScope> options;
  final ValueChanged<FoodListScope> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String label(FoodListScope s) => switch (s) {
      FoodListScope.all => l.foodScopeAll,
      FoodListScope.mine => l.foodScopeMine,
      FoodListScope.valueLibrary => l.foodScopeLibrary,
      _ => s.json ?? '',
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: SegmentedButton<FoodListScope>(
        showSelectedIcon: false,
        segments: [
          for (final s in options)
            ButtonSegment(value: s, label: Text(label(s))),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
