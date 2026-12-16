import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/app_snack.dart';
import 'review_dialog.dart';
import 'review_widgets.dart';
import 'reviews_repository.dart';

/// All weekly reviews of a client, newest first, a page at a time. For the
/// coach ([isCoach]) their own reviews have Edit and Delete.
class WeeklyReviewsPage extends ConsumerStatefulWidget {
  const WeeklyReviewsPage({
    super.key,
    required this.clientId,
    required this.isCoach,
  });

  final String clientId;
  final bool isCoach;

  @override
  ConsumerState<WeeklyReviewsPage> createState() => _WeeklyReviewsPageState();
}

class _WeeklyReviewsPageState extends ConsumerState<WeeklyReviewsPage> {
  /// How many pages are shown (Load more adds one).
  int _pages = 1;

  ({String clientId, int page}) _key(int page) =>
      (clientId: widget.clientId, page: page);

  Future<void> _delete(WeeklyReview review) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.reviewsDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.reviewsDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(reviewsRepositoryProvider)
          .delete(widget.clientId, review.id);
    } catch (e) {
      final error = e is ApiError ? e : const ApiError(code: 'UNKNOWN');
      showAppSnackOn(messenger, errorMessage(l, error), kind: SnackKind.error);
    }
    // Also after a failure: the review may be gone or no longer ours.
    if (mounted) invalidateReviews(ref, widget.clientId);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final myId = auth is SignedIn ? auth.user.id : null;
    final pages = [
      for (var i = 0; i < _pages; i++) ref.watch(reviewsPageProvider(_key(i))),
    ];

    // The pages loaded so far, in order, up to the first one still pending.
    // Offset paging can repeat a review when one is written in between.
    final items = <WeeklyReview>[];
    final seen = <String>{};
    WeeklyReviewPage? lastLoaded;
    AsyncValue<WeeklyReviewPage>? pending;
    var pendingIndex = 0;
    for (final (i, value) in pages.indexed) {
      final page = value.value;
      if (page == null) {
        pending = value;
        pendingIndex = i;
        break;
      }
      items.addAll(page.items.where((r) => seen.add(r.id)));
      lastLoaded = page;
    }

    Widget? tail;
    if (pending?.error case final error?) {
      tail = _LoadError(
        error: error is ApiError ? error : const ApiError(code: 'UNKNOWN'),
        onRetry: () => ref.invalidate(reviewsPageProvider(_key(pendingIndex))),
      );
    } else if (pending != null) {
      tail = const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (lastLoaded != null &&
        lastLoaded.page + 1 < lastLoaded.totalPages) {
      tail = Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: () => setState(() => _pages++),
          child: Text(l.reviewsLoadMore),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            Row(
              children: [
                if (widget.isCoach) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () =>
                        context.go(Routes.coachClient(widget.clientId)),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    l.reviewsCardTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (lastLoaded != null)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.isEmpty)
                      Text(
                        l.reviewsEmpty,
                        style: Theme.of(context).textTheme.bodyMedium!.muted,
                      ),
                    for (final (i, r) in items.indexed) ...[
                      if (i > 0) const Divider(height: 16),
                      ReviewTile(
                        key: ValueKey(r.id),
                        review: r,
                        showCoach: !widget.isCoach || r.coach.id != myId,
                        onEdit: widget.isCoach && r.canEdit
                            ? () => showReviewDialog(
                                context,
                                clientId: widget.clientId,
                                editing: r,
                              )
                            : null,
                        onDelete: widget.isCoach && r.canEdit
                            ? () => _delete(r)
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            if (tail != null) ...[const SizedBox(height: 16), tail],
          ],
        );
      },
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final ApiError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          errorMessage(l, error),
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
