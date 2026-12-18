import 'package:flutter/material.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/tokens.dart';
import 'review_format.dart';

/// Read-only row of five stars.
class ReviewStars extends StatelessWidget {
  const ReviewStars({super.key, required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.reviewsStars(rating),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= rating ? Icons.star : Icons.star_border,
              size: 20,
              color: i <= rating ? AppTokens.accent : AppTokens.textSubtle,
            ),
        ],
      ),
    );
  }
}

/// Five tappable stars; tapping the n-th reports n.
class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: l.reviewsStars(i),
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            padding: EdgeInsets.zero,
            onPressed: () => onChanged(i),
            icon: Icon(
              i <= value ? Icons.star : Icons.star_border,
              color: i <= value ? AppTokens.accent : AppTokens.textSubtle,
            ),
          ),
      ],
    );
  }
}

enum _ReviewAction { edit, delete }

/// One review: week, stars, message, optionally the coach, and an edit /
/// delete menu when the callbacks are given. [maxLines] clamps the message.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.showCoach = false,
    this.onEdit,
    this.onDelete,
    this.maxLines,
  });

  final WeeklyReview review;
  final bool showCoach;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final coach = '${review.coach.firstName} ${review.coach.lastName}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      weekLabel(review.weekStart, locale),
                      style: text.titleSmall,
                    ),
                    ReviewStars(rating: review.rating),
                  ],
                ),
                if (showCoach) ...[
                  const SizedBox(height: 2),
                  Text(
                    l.reviewsByCoach(coach),
                    style: text.bodySmall?.copyWith(color: AppTokens.textMuted),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  review.message,
                  style: text.bodyMedium,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            PopupMenuButton<_ReviewAction>(
              icon: const Icon(Icons.more_vert, color: AppTokens.textMuted),
              onSelected: (a) => switch (a) {
                _ReviewAction.edit => onEdit?.call(),
                _ReviewAction.delete => onDelete?.call(),
              },
              itemBuilder: (_) => [
                if (onEdit != null)
                  PopupMenuItem(
                    value: _ReviewAction.edit,
                    child: Text(l.reviewsEditTitle),
                  ),
                if (onDelete != null)
                  PopupMenuItem(
                    value: _ReviewAction.delete,
                    child: Text(
                      l.reviewsDeleteAction,
                      style: const TextStyle(color: AppTokens.errorText),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
