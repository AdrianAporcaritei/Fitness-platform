import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/errors/api_error.dart';

/// A client's nutrition targets. Failures are thrown as [ApiError].
class NutritionTargetsRepository {
  NutritionTargetsRepository(this._api);

  final ApiClient _api;

  /// All targets, newest first as the server returns them.
  Future<List<NutritionTarget>> list(String clientId) =>
      apiCall(() => _api.openapi.listNutritionTargets(clientId: clientId));

  /// The calculation for the given parameters (server defaults when unset).
  /// Nothing is saved.
  Future<NutritionCalculation> preview(
    String clientId,
    NutritionCalculationRequest body,
  ) => apiCall(
    () => _api.openapi.previewNutritionTarget(clientId: clientId, body: body),
  );

  Future<NutritionTarget> create(
    String clientId,
    NutritionTargetRequest body,
  ) => apiCall(
    () => _api.openapi.createNutritionTarget(clientId: clientId, body: body),
  );
}

final nutritionTargetsRepositoryProvider = Provider<NutritionTargetsRepository>(
  (ref) => NutritionTargetsRepository(ref.watch(apiProvider)),
);

/// No automatic retry: the card shows the error and a Retry button. After a
/// save, `ref.invalidate(nutritionTargetsProvider(clientId))`.
final nutritionTargetsProvider = FutureProvider.autoDispose
    .family<List<NutritionTarget>, String>(
      (ref, clientId) =>
          ref.watch(nutritionTargetsRepositoryProvider).list(clientId),
      retry: (_, _) => null,
    );
