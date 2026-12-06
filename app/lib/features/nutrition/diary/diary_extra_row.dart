import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../foods/nutrition_format.dart';

/// "150 g", "2 portions · 100 g" or "1.5 servings".
String diaryEntryAmount(AppLocalizations l, NumberFormat n, DiaryEntry e) {
  if (e.kind == MealItemKind.recipe) {
    final servings = e.servings ?? 0;
    return l.diaryServings(servings, n.format(servings));
  }
  final grams = n.format(e.quantityG ?? 0);
  final count = e.portionCount;
  return count == null
      ? '$grams g'
      : l.diaryPortions(count, n.format(count), grams);
}

enum _Action { changeAmount, move, delete }

/// One extra of the diary: name, amount and kcal. With [onMove] and
/// [onDelete] it gets a menu (Change amount, Move to…, Delete); a null
/// [onChangeAmount] disables Change amount.
class DiaryExtraRow extends StatelessWidget {
  const DiaryExtraRow({
    super.key,
    required this.entry,
    this.onChangeAmount,
    this.onMove,
    this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback? onChangeAmount;
  final VoidCallback? onMove;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = nutritionNumber(context);
    final move = onMove;
    final delete = onDelete;
    return Padding(
      key: Key('diary-extra-${entry.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  diaryEntryAmount(l, n, entry),
                  style: const TextStyle(color: AppTokens.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('${n.format(entry.nutrients.kcal)} kcal'),
          if (move != null && delete != null)
            PopupMenuButton<_Action>(
              key: Key('diary-extra-menu-${entry.id}'),
              tooltip: l.openMenu,
              onSelected: (a) => switch (a) {
                _Action.changeAmount => onChangeAmount?.call(),
                _Action.move => move(),
                _Action.delete => delete(),
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _Action.changeAmount,
                  enabled: onChangeAmount != null,
                  child: Text(l.diaryChangeAmount),
                ),
                PopupMenuItem(value: _Action.move, child: Text(l.diaryMoveTo)),
                PopupMenuItem(
                  value: _Action.delete,
                  child: Text(l.diaryDelete),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
