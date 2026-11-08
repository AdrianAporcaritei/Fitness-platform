import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';

/// The signed-in client's own workouts. Failures are thrown as [ApiError].
class ClientWorkoutsRepository {
  ClientWorkoutsRepository(this._api);

  final ApiClient _api;

  static const pageSize = 20;

  Future<ClientTodayResponse> today() =>
      apiCall(() => _api.openapi.getClientToday());

  Future<ClientWorkoutPage> upcoming(int page) => apiCall(
    () => _api.openapi.listClientUpcoming(page: page, size: pageSize),
  );

  Future<ClientWorkoutPage> history(int page) =>
      apiCall(() => _api.openapi.listClientHistory(page: page, size: pageSize));

  Future<ClientWorkoutResponse> get(String id) =>
      apiCall(() => _api.openapi.getClientWorkout(id: id));

  Future<ClientWorkoutResponse> start(String id) =>
      apiCall(() => _api.openapi.startClientWorkout(id: id));

  Future<ClientWorkoutResponse> cancel(String id) =>
      apiCall(() => _api.openapi.cancelClientWorkout(id: id));

  Future<ClientWorkoutResponse> skip(String id, String? reason) => apiCall(
    () => _api.openapi.skipClientWorkout(
      id: id,
      body: SkipWorkoutRequest(reason: reason),
    ),
  );

  Future<ClientWorkoutResponse> finish(
    String id, {
    int? effort,
    int? rating,
    String? comment,
  }) => apiCall(
    () => _api.openapi.finishClientWorkout(
      id: id,
      body: FinishWorkoutRequest(
        perceivedExertion: effort,
        rating: rating,
        comment: comment,
      ),
    ),
  );

  Future<ClientWorkoutResponse> rate(String id, int rating) => apiCall(
    () => _api.openapi.rateClientWorkout(
      id: id,
      body: RateWorkoutRequest(rating: rating),
    ),
  );

  Future<ClientWorkoutSetResponse> logSet(
    String id,
    String setId,
    LogSetRequest body,
  ) => apiCall(
    () => _api.openapi.logClientWorkoutSet(id: id, setId: setId, body: body),
  );
}

final clientWorkoutsRepositoryProvider = Provider<ClientWorkoutsRepository>(
  (ref) => ClientWorkoutsRepository(ref.watch(apiProvider)),
);

// No automatic retry: pages show the error and a Retry button. Refresh after
// a change with `ref.invalidate`.
final clientTodayProvider = FutureProvider.autoDispose<ClientTodayResponse>(
  (ref) => ref.watch(clientWorkoutsRepositoryProvider).today(),
  retry: (_, _) => null,
);

final clientUpcomingProvider = FutureProvider.autoDispose
    .family<ClientWorkoutPage, int>(
      (ref, page) => ref.watch(clientWorkoutsRepositoryProvider).upcoming(page),
      retry: (_, _) => null,
    );

final clientHistoryProvider = FutureProvider.autoDispose
    .family<ClientWorkoutPage, int>(
      (ref, page) => ref.watch(clientWorkoutsRepositoryProvider).history(page),
      retry: (_, _) => null,
    );

final clientWorkoutProvider = FutureProvider.autoDispose
    .family<ClientWorkoutResponse, String>(
      (ref, id) => ref.watch(clientWorkoutsRepositoryProvider).get(id),
      retry: (_, _) => null,
    );
