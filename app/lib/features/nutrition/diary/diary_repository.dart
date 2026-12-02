import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart' hide MealPlanPage;
import '../../../core/errors/api_error.dart';
import '../../../core/locale/locale_controller.dart';
import '../../coach/workouts/calendar/calendar_dates.dart';

/// A client's food diary. Failures are thrown as [ApiError]. Every write
/// returns the whole updated day.
class DiaryRepository {
  DiaryRepository(this._api);

  final ApiClient _api;

  Future<DiaryDay> day(String clientId, DateTime date) => apiCall(
    () => _api.openapi.getDiaryDay(clientId: clientId, date: isoDate(date)),
  );

  /// Daily eaten totals between [from] and [to] (both or neither; neither
  /// means the server's current week).
  Future<DiaryRange> range(String clientId, {DateTime? from, DateTime? to}) =>
      apiCall(
        () => _api.openapi.listDiaryDays(
          clientId: clientId,
          from: from == null ? null : isoDate(from),
          to: to == null ? null : isoDate(to),
        ),
      );

  Future<DiaryDay> setEaten(
    String clientId,
    DateTime date,
    String mealId,
    bool eaten,
  ) => apiCall(
    () => _api.openapi.setMealEaten(
      clientId: clientId,
      date: isoDate(date),
      mealId: mealId,
      body: MealEatenRequest(eaten: eaten),
    ),
  );

  Future<DiaryDay> addEntry(
    String clientId,
    DateTime date,
    DiaryEntryRequest body,
  ) => apiCall(
    () => _api.openapi.addDiaryEntry(
      clientId: clientId,
      date: isoDate(date),
      body: body,
    ),
  );

  Future<DiaryDay> patchEntry(
    String clientId,
    DateTime date,
    String entryId,
    DiaryEntryPatchRequest body,
  ) => apiCall(
    () => _api.openapi.patchDiaryEntry(
      clientId: clientId,
      date: isoDate(date),
      entryId: entryId,
      body: body,
    ),
  );

  Future<DiaryDay> deleteEntry(
    String clientId,
    DateTime date,
    String entryId,
  ) => apiCall(
    () => _api.openapi.deleteDiaryEntry(
      clientId: clientId,
      date: isoDate(date),
      entryId: entryId,
    ),
  );

  Future<DiaryDay> saveNotes(String clientId, DateTime date, String? notes) =>
      apiCall(
        () => _api.openapi.saveDiaryNotes(
          clientId: clientId,
          date: isoDate(date),
          body: DiaryNotesRequest(notes: notes),
        ),
      );
}

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => DiaryRepository(ref.watch(apiProvider)),
);

/// One diary day. Names follow the UI language, so it watches the locale.
/// No automatic retry.
final diaryDayProvider = FutureProvider.autoDispose
    .family<DiaryDay, ({String clientId, DateTime date})>((ref, key) {
      ref.watch(localeControllerProvider);
      return ref.watch(diaryRepositoryProvider).day(key.clientId, key.date);
    }, retry: (_, _) => null);

/// Eaten totals of the week starting on [weekStart] (a Monday).
final diaryRangeProvider = FutureProvider.autoDispose
    .family<DiaryRange, ({String clientId, DateTime weekStart})>((ref, key) {
      return ref
          .watch(diaryRepositoryProvider)
          .range(
            key.clientId,
            from: key.weekStart,
            to: addDays(key.weekStart, 6),
          );
    }, retry: (_, _) => null);
