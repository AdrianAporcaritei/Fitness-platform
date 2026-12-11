import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart' hide MealPlanPage;
import '../../core/errors/api_error.dart';
import '../../core/locale/locale_controller.dart';
import '../coach/workouts/calendar/calendar_dates.dart';

/// A client's overview. Failures are thrown as [ApiError].
class OverviewRepository {
  OverviewRepository(this._api);

  final ApiClient _api;

  /// [date] null lets the server pick the client's today.
  Future<ClientOverview> overview(String clientId, {DateTime? date}) => apiCall(
    () => _api.openapi.getClientOverview(
      clientId: clientId,
      date: date == null ? null : isoDate(date),
    ),
  );
}

final overviewRepositoryProvider = Provider<OverviewRepository>(
  (ref) => OverviewRepository(ref.watch(apiProvider)),
);

/// The overview of one day. Food names follow the UI language, so it watches
/// the locale. No automatic retry.
final overviewProvider = FutureProvider.autoDispose
    .family<ClientOverview, ({String clientId, DateTime? date})>((ref, key) {
      ref.watch(localeControllerProvider);
      return ref
          .watch(overviewRepositoryProvider)
          .overview(key.clientId, date: key.date);
    }, retry: (_, _) => null);
