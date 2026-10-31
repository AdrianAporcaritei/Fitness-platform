import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/api/generated/export.dart';
import '../../../../core/errors/api_error.dart';
import 'calendar_dates.dart';
import 'calendar_query.dart';

/// The coach's calendar and scheduled workouts. Failures are thrown as
/// [ApiError].
class CalendarRepository {
  CalendarRepository(this._api);

  final ApiClient _api;

  Future<List<CalendarEntry>> list(CalendarRange r, String? clientId) =>
      apiCall(
        () => _api.openapi.listCalendar(
          from: isoDate(r.from),
          to: isoDate(r.to),
          clientId: clientId,
        ),
      );

  Future<ScheduledWorkout> book({
    required String clientId,
    required String workoutId,
    required DateTime date,
  }) => apiCall(
    () => _api.openapi.bookWorkout(
      body: BookWorkoutRequest(
        clientId: clientId,
        workoutId: workoutId,
        date: date,
      ),
    ),
  );

  Future<ScheduledWorkout> get(String id) =>
      apiCall(() => _api.openapi.getScheduledWorkout(id: id));

  Future<ScheduledWorkout> update(String id, ScheduledWorkoutRequest body) =>
      apiCall(() => _api.openapi.updateScheduledWorkout(id: id, body: body));

  Future<void> delete(String id) =>
      apiCall(() => _api.openapi.deleteScheduledWorkout(id: id));
}

final calendarRepositoryProvider = Provider<CalendarRepository>(
  (ref) => CalendarRepository(ref.watch(apiProvider)),
);

/// The entries of a range. No automatic retry: the page shows the error and a
/// Retry button. Refresh after a change with `ref.invalidate`.
final calendarEntriesProvider = FutureProvider.autoDispose
    .family<List<CalendarEntry>, ({CalendarRange range, String? clientId})>(
      (ref, args) =>
          ref.watch(calendarRepositoryProvider).list(args.range, args.clientId),
      retry: (_, _) => null,
    );

/// One scheduled workout by id. No automatic retry.
final scheduledWorkoutProvider = FutureProvider.autoDispose
    .family<ScheduledWorkout, String>(
      (ref, id) => ref.watch(calendarRepositoryProvider).get(id),
      retry: (_, _) => null,
    );
