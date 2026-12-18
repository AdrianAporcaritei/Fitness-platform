import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../coach/workouts/calendar/calendar_dates.dart';

/// The coaches' nutrition feedback on a client's day. Failures are thrown as
/// [ApiError].
class NutritionFeedbackRepository {
  NutritionFeedbackRepository(this._api);

  final ApiClient _api;

  Future<NutritionDayReviews> list(String clientId, DateTime date) => apiCall(
    () => _api.openapi.listNutritionDayReviews(
      clientId: clientId,
      date: isoDate(date),
    ),
  );

  /// Creates or replaces the caller's feedback for the day.
  Future<NutritionDayReview> set(
    String clientId,
    DateTime date,
    SetNutritionDayReviewRequest body,
  ) => apiCall(
    () => _api.openapi.setNutritionDayReview(
      clientId: clientId,
      date: isoDate(date),
      body: body,
    ),
  );

  Future<void> delete(String clientId, DateTime date) => apiCall(
    () => _api.openapi.deleteNutritionDayReview(
      clientId: clientId,
      date: isoDate(date),
    ),
  );
}

final nutritionFeedbackRepositoryProvider =
    Provider<NutritionFeedbackRepository>(
      (ref) => NutritionFeedbackRepository(ref.watch(apiProvider)),
    );

/// The feedback of one day ([date] is a calendar day, time ignored). No
/// automatic retry; invalidate it after a write.
final nutritionFeedbackProvider = FutureProvider.autoDispose
    .family<NutritionDayReviews, ({String clientId, DateTime date})>(
      (ref, key) => ref
          .watch(nutritionFeedbackRepositoryProvider)
          .list(key.clientId, key.date),
      retry: (_, _) => null,
    );
