import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../client_profile/section_card.dart';
import 'review_dialog.dart';
import 'review_widgets.dart';
import 'reviews_repository.dart';

/// The client's latest weekly review, with Write review ([canWrite]) and
/// See all. [isCoach] picks the coach variant; the client variant is
/// read-only, always names the coach and renders nothing (not even spacing)
/// while loading, on error or without reviews.
class WeeklyReviewsCard extends ConsumerWidget {
  const WeeklyReviewsCard({
    super.key,
    required this.clientId,
    required this.isCoach,
    required this.canWrite,
  });

  final String clientId;
  final bool isCoach;
  final bool canWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final myId = auth is SignedIn ? auth.user.id : null;
    final value = ref.watch(latestReviewProvider(clientId));
    if (!isCoach && value.value?.items.isEmpty != false) {
      return const SizedBox.shrink();
    }
    return SectionCard.async<WeeklyReviewPage>(
      title: isCoach ? l.reviewsCardTitle : l.reviewsClientCardTitle,
      action: isCoach && canWrite
          ? TextButton.icon(
              onPressed: () => showReviewDialog(context, clientId: clientId),
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: Text(l.reviewsWrite),
            )
          : null,
      value: value,
      onRetry: () => ref.invalidate(latestReviewProvider(clientId)),
      data: (page) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (page.items.firstOrNull case final latest?)
            ReviewTile(
              review: latest,
              showCoach: !isCoach || latest.coach.id != myId,
              maxLines: 3,
            )
          else
            Text(
              l.reviewsEmpty,
              style: Theme.of(context).textTheme.bodyMedium!.muted,
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(
              isCoach ? Routes.coachClientReviews(clientId) : Routes.reviews,
            ),
            child: Text(l.reviewsSeeAll),
          ),
        ],
      ),
    );
  }
}
