import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';

/// A client's weekly reviews. Failures are thrown as [ApiError].
class ReviewsRepository {
  ReviewsRepository(this._api);

  final ApiClient _api;

  Future<WeeklyReviewPage> list(
    String clientId, {
    int page = 0,
    int size = 20,
  }) => apiCall(
    () => _api.openapi.listWeeklyReviews(
      clientId: clientId,
      page: page,
      size: size,
    ),
  );

  Future<WeeklyReview> create(
    String clientId,
    CreateWeeklyReviewRequest body,
  ) => apiCall(
    () => _api.openapi.createWeeklyReview(clientId: clientId, body: body),
  );

  Future<WeeklyReview> update(
    String clientId,
    String id,
    UpdateWeeklyReviewRequest body,
  ) => apiCall(
    () =>
        _api.openapi.updateWeeklyReview(clientId: clientId, id: id, body: body),
  );

  Future<void> delete(String clientId, String id) => apiCall(
    () => _api.openapi.deleteWeeklyReview(clientId: clientId, id: id),
  );
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepository(ref.watch(apiProvider)),
);

/// The newest review (page of one, also carries the week bounds). No
/// automatic retry. After a write, [invalidateReviews].
final latestReviewProvider = FutureProvider.autoDispose
    .family<WeeklyReviewPage, String>(
      (ref, clientId) =>
          ref.watch(reviewsRepositoryProvider).list(clientId, size: 1),
      retry: (_, _) => null,
    );

/// The first 50 reviews, for the write dialog's week picker.
final recentReviewsProvider = FutureProvider.autoDispose
    .family<WeeklyReviewPage, String>(
      (ref, clientId) =>
          ref.watch(reviewsRepositoryProvider).list(clientId, size: 50),
      retry: (_, _) => null,
    );

/// One page (20 items, newest first) of the all-reviews page.
final reviewsPageProvider = FutureProvider.autoDispose
    .family<WeeklyReviewPage, ({String clientId, int page})>(
      (ref, key) => ref
          .watch(reviewsRepositoryProvider)
          .list(key.clientId, page: key.page),
      retry: (_, _) => null,
    );

/// Refreshes every review provider of [clientId] after a create, update or
/// delete.
void invalidateReviews(WidgetRef ref, String clientId) {
  ref.invalidate(latestReviewProvider(clientId));
  ref.invalidate(recentReviewsProvider(clientId));
  // Every loaded page of the list, since items shift between pages.
  ref.invalidate(reviewsPageProvider);
}
