import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';

/// The coach's dashboard across all clients. Failures are thrown as
/// [ApiError].
class DashboardRepository {
  DashboardRepository(this._api);

  final ApiClient _api;

  Future<CoachDashboard> dashboard() =>
      apiCall(() => _api.openapi.getCoachDashboard());
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(apiProvider)),
);

/// The dashboard. No automatic retry; the page offers a refresh.
final coachDashboardProvider = FutureProvider.autoDispose<CoachDashboard>(
  (ref) => ref.watch(dashboardRepositoryProvider).dashboard(),
  retry: (_, _) => null,
);
