import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';
import '../../core/time.dart';
import 'progress_metrics.dart';

/// A client's body measurements. Failures are thrown as [ApiError].
class ProgressRepository {
  ProgressRepository(this._api);

  final ApiClient _api;

  /// Entries on or after [from] (all when null), newest first as the server
  /// returns them.
  Future<List<Measurement>> list(String clientId, {DateTime? from}) async {
    final list = await apiCall(
      () => _api.openapi.listMeasurements(
        clientId: clientId,
        from: from == null ? null : _day(from),
      ),
    );
    return list.items;
  }

  Future<Measurement> create(String clientId, MeasurementRequest body) =>
      apiCall(
        () => _api.openapi.createMeasurement(clientId: clientId, body: body),
      );

  Future<Measurement> update(
    String clientId,
    String id,
    MeasurementRequest body,
  ) => apiCall(
    () =>
        _api.openapi.updateMeasurement(clientId: clientId, id: id, body: body),
  );

  Future<void> delete(String clientId, String id) =>
      apiCall(() => _api.openapi.deleteMeasurement(clientId: clientId, id: id));

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(apiProvider)),
);

/// No automatic retry: the page shows the error and a Retry button. After a
/// write, `ref.invalidate(measurementsProvider)`.
final measurementsProvider = FutureProvider.autoDispose
    .family<List<Measurement>, ({String clientId, ProgressRange range})>(
      (ref, key) => ref
          .watch(progressRepositoryProvider)
          .list(key.clientId, from: key.range.from(ref.read(nowProvider)())),
      retry: (_, _) => null,
    );
