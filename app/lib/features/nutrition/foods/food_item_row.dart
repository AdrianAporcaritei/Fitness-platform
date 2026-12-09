import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/tokens.dart';
import 'nutrition_format.dart';

/// A small label next to an item's name. [warn] shows it in red (a deleted
/// food or recipe).
@immutable
class ItemTag {
  const ItemTag(this.label, {this.warn = false});

  final String label;
  final bool warn;
}

/// An item's name in bold followed by its tags.
class ItemTitle extends StatelessWidget {
  const ItemTitle({
    super.key,
    required this.title,
    this.tags = const [],
    this.struck = false,
  });

  final String title;
  final List<ItemTag> tags;

  /// Strikes the name through (a removed item).
  final bool struck;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(decoration: struck ? TextDecoration.lineThrough : null),
      ),
      for (final tag in tags)
        Chip(
          label: Text(
            tag.label,
            style: tag.warn
                ? Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: AppTokens.errorText)
                : null,
          ),
          visualDensity: VisualDensity.compact,
        ),
    ],
  );
}

/// The saved values of an item, shown while it has not been edited.
@immutable
class ItemValues {
  const ItemValues({
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fibreG,
  });

  final num kcal;
  final num proteinG;
  final num carbsG;
  final num fatG;
  final num? fibreG;
}

/// One editable food-like row: the title with its tags, move and remove
/// buttons, the saved values, the portion size, the amount input ([body])
/// and the error messages. A null move callback disables its button.
class FoodItemRow extends StatelessWidget {
  const FoodItemRow({
    super.key,
    required this.title,
    required this.body,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.removeTooltip,
    this.saved,
    this.portion,
    this.errors = const [],
    this.footer,
    this.enabled = true,
  });

  final Widget title;
  final Widget body;
  final VoidCallback? onRemove;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final String removeTooltip;

  /// Null hides the saved values.
  final ItemValues? saved;

  /// "1 egg = 50 g", or null.
  final String? portion;

  /// Error messages for this row (shown under it).
  final List<String> errors;

  /// Shown last, under the errors.
  final Widget? footer;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final saved = this.saved;
    final muted = Theme.of(context).textTheme.bodyMedium!.muted;
    final errorStyle = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: Theme.of(context).colorScheme.error);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: title),
              IconButton(
                tooltip: l.recipeMoveUp,
                onPressed: enabled ? onMoveUp : null,
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: l.recipeMoveDown,
                onPressed: enabled ? onMoveDown : null,
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton(
                tooltip: removeTooltip,
                onPressed: enabled ? onRemove : null,
                color: AppTokens.errorText,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (saved != null) ...[
            Text('${n.format(saved.kcal)} kcal', style: muted),
            Text(
              macroLine(
                l,
                n,
                protein: saved.proteinG.toDouble(),
                carbs: saved.carbsG.toDouble(),
                fat: saved.fatG.toDouble(),
                fibre: saved.fibreG?.toDouble(),
              ),
              style: muted,
            ),
          ],
          if (portion != null) Text(portion!, style: muted),
          const SizedBox(height: 8),
          body,
          for (final message in errors)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(message, style: errorStyle),
            ),
          ?footer,
        ],
      ),
    );
  }
}
